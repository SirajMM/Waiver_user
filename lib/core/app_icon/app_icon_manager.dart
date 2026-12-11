import 'dart:async';
import 'dart:developer';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'app_icon_config.dart';
import 'app_icon_constants.dart';
import 'app_icon_registry.dart';
import 'app_icon_remote_config.dart';
import 'app_icon_result.dart';
import 'app_icon_service.dart';
import 'app_icon_store.dart';

/// Keeps the launcher icon in line with Remote Config.
///
/// Registered in `MainBinding`; [start] is called once after `runApp` and is not
/// awaited, so it can never delay startup. A sync also runs on every resume, and
/// on every pause.
///
/// Android: disabling the activity-alias the running task was launched from makes
/// the system finish that task, which would close the app in front of the user. So
/// on Android the switch is decided while in the foreground but applied only once
/// the app is in the background (on pause); the next launch opens from the new icon.
/// iOS is the opposite: the switch is only allowed while the app is active.
///
/// Guarantees:
/// * never throws (every error is caught and logged under `AppIcon`);
/// * one sync at a time — a call during a running sync gets the same Future;
/// * no native call when the right icon is already active (idempotent);
/// * state is stored only after the native call succeeds;
/// * a failed target is not retried for [AppIconConstants.failureBackoff], and
///   the module's own fetch runs at most every [AppIconConstants.fetchThrottle],
///   so nothing retries in a loop.
class AppIconManager extends GetxService with WidgetsBindingObserver {
  /// Creates the manager. All collaborators are injectable for tests.
  AppIconManager({
    AppIconService? service,
    AppIconRemoteSource? remote,
    AppIconStore? store,
    AppIconRegistry? registry,
    DateTime Function()? clock,
    bool? applyOnlyInBackground,
    bool Function()? isForeground,
  })  : _service = service ?? MethodChannelAppIconService(),
        _remote = remote ?? FirebaseAppIconRemoteSource(),
        _store = store ?? GetStorageAppIconStore(),
        _registry = registry ?? AppIconRegistry.bundled(),
        _clock = clock ?? DateTime.now,
        _applyOnlyInBackground = applyOnlyInBackground ?? (!kIsWeb && Platform.isAndroid),
        _isForeground = isForeground ?? _bindingInForeground;

  final AppIconService _service;
  final AppIconRemoteSource _remote;
  final AppIconStore _store;
  final AppIconRegistry _registry;
  final DateTime Function() _clock;
  final bool _applyOnlyInBackground;
  final bool Function() _isForeground;

  // Unknown (before the first frame) counts as foreground, the safe side on Android.
  static bool _bindingInForeground() {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;
  }

  Future<AppIconSyncOutcome>? _inFlight;
  bool _started = false;

  /// Starts observing the app lifecycle and runs the first sync in the
  /// background. Safe to call more than once.
  void start() {
    if (_started) return;
    _started = true;
    try {
      WidgetsBinding.instance.addObserver(this);
    } catch (e) {
      log('lifecycle observer not added: $e', name: AppIconConstants.logName);
    }
    unawaited(sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(sync());
    } else if (state == AppLifecycleState.paused) {
      // A sync started in the foreground decided to wait; run again now that we
      // are in the background so the pending switch is applied.
      final running = _inFlight;
      unawaited(running == null ? sync() : running.then((_) => sync()));
    }
  }

  @override
  void onClose() {
    if (_started) WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Runs one sync, or joins the one already running. Never throws.
  Future<AppIconSyncOutcome> sync() => _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<AppIconSyncOutcome> _run() async {
    try {
      // 1. Apply what is already cached, so offline devices still switch on time.
      final cached = _remote.readCached();
      var outcome = await _apply(cached);

      // 2. Refresh at most every fetchThrottle, then re-apply only if it changed.
      if (_fetchDue()) {
        // Recorded before the attempt, so a failing network isn't retried on
        // every resume.
        await _store.write(AppIconConstants.storeLastFetchMs, _clock().millisecondsSinceEpoch);
        try {
          await _remote.refresh();
          final fresh = _remote.readCached();
          if (fresh != cached) outcome = await _apply(fresh);
        } catch (e) {
          log('remote config refresh failed, using cached values: $e', name: AppIconConstants.logName);
        }
      }
      return outcome;
    } catch (e, st) {
      log('sync failed', error: e, stackTrace: st, name: AppIconConstants.logName);
      return AppIconSyncOutcome.error;
    }
  }

  bool _fetchDue() {
    final last = _store.readInt(AppIconConstants.storeLastFetchMs);
    if (last == null) return true;
    final elapsed = _clock().millisecondsSinceEpoch - last;
    // A negative value means the device clock moved back; fetch rather than wait.
    return elapsed < 0 || elapsed >= AppIconConstants.fetchThrottle.inMilliseconds;
  }

  Future<AppIconSyncOutcome> _apply(AppIconRemoteValues values) async {
    final registry = _registry.restrictTo(await _service.getSupportedIcons());
    final decision = AppIconConfig.resolve(
      globalEnabled: values.enabled,
      rawConfig: values.rawConfig,
      nowUtc: _clock().toUtc(),
      registry: registry,
    );
    final target = decision.iconId;

    final current = await _service.getCurrentIcon();
    if (current == null) {
      log('icon switching unsupported here ($decision)', name: AppIconConstants.logName);
      return AppIconSyncOutcome.unsupported;
    }
    if (current == target) {
      await _store.write(AppIconConstants.storeLastApplied, current);
      log('already active: $decision', name: AppIconConstants.logName);
      return AppIconSyncOutcome.alreadyActive;
    }

    if (_recentlyFailed(target)) {
      log('skipping $target, failed recently', name: AppIconConstants.logName);
      return AppIconSyncOutcome.skippedAfterFailure;
    }

    if (_applyOnlyInBackground && _isForeground()) {
      log('switch to $target waits for background ($decision)', name: AppIconConstants.logName);
      return AppIconSyncOutcome.deferred;
    }

    final result = target == registry.defaultId
        ? await _service.restoreDefault()
        : await _service.changeIcon(target);

    switch (result) {
      case AppIconChanged():
        await _store.write(AppIconConstants.storeLastApplied, target);
        await _store.remove(AppIconConstants.storeFailedTarget);
        await _store.remove(AppIconConstants.storeFailedAtMs);
        log('changed $current -> $target ($decision)', name: AppIconConstants.logName);
        return AppIconSyncOutcome.changed;
      case AppIconUnsupported(:final reason):
        log('unsupported: $reason', name: AppIconConstants.logName);
        return AppIconSyncOutcome.unsupported;
      case AppIconDeferred(:final reason):
        log('deferred: $reason', name: AppIconConstants.logName);
        return AppIconSyncOutcome.deferred;
      case AppIconFailed(:final code, :final message):
        await _store.write(AppIconConstants.storeFailedTarget, target);
        await _store.write(AppIconConstants.storeFailedAtMs, _clock().millisecondsSinceEpoch);
        log('change to $target failed: $code $message', name: AppIconConstants.logName);
        return AppIconSyncOutcome.failed;
    }
  }

  bool _recentlyFailed(String target) {
    if (_store.readString(AppIconConstants.storeFailedTarget) != target) return false;
    final at = _store.readInt(AppIconConstants.storeFailedAtMs);
    if (at == null) return false;
    final elapsed = _clock().millisecondsSinceEpoch - at;
    return elapsed >= 0 && elapsed < AppIconConstants.failureBackoff.inMilliseconds;
  }
}
