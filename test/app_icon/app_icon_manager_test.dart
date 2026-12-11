import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/core/app_icon/app_icon_constants.dart';
import 'package:waiver_user/core/app_icon/app_icon_manager.dart';
import 'package:waiver_user/core/app_icon/app_icon_remote_config.dart';
import 'package:waiver_user/core/app_icon/app_icon_result.dart';
import 'package:waiver_user/core/app_icon/app_icon_service.dart';
import 'package:waiver_user/core/app_icon/app_icon_store.dart';

class FakeService implements AppIconService {
  String? current = 'default';
  Set<String> supported = {'default', 'christmas', 'new_year_eve', 'new_year'};
  AppIconResult Function(String id)? onChange;
  final calls = <String>[];
  Completer<void>? gate;

  @override
  Future<Set<String>> getSupportedIcons() async => supported;

  @override
  Future<String?> getCurrentIcon() async => current;

  @override
  Future<AppIconResult> changeIcon(String iconId) async {
    calls.add(iconId);
    if (gate != null) await gate!.future;
    final r = onChange?.call(iconId) ?? const AppIconChanged();
    if (r is AppIconChanged) current = iconId;
    return r;
  }

  @override
  Future<AppIconResult> restoreDefault() => changeIcon('default');
}

class FakeRemote implements AppIconRemoteSource {
  AppIconRemoteValues cached = const AppIconRemoteValues(enabled: false, rawConfig: null);
  AppIconRemoteValues? afterFetch;
  Object? fetchError;
  int fetches = 0;

  @override
  AppIconRemoteValues readCached() => cached;

  @override
  Future<void> refresh() async {
    fetches++;
    if (fetchError != null) throw fetchError!;
    if (afterFetch != null) cached = afterFetch!;
  }
}

class MemoryStore implements AppIconStore {
  final data = <String, Object>{};

  @override
  int? readInt(String key) => data[key] is int ? data[key] as int : null;

  @override
  String? readString(String key) => data[key] is String ? data[key] as String : null;

  @override
  Future<void> write(String key, Object value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}

String christmasConfig() => jsonEncode({
      'schema_version': 1,
      'enabled': true,
      'default_icon': 'default',
      'active_icon': 'christmas',
      'start_date': '2026-12-23T18:30:00Z',
      'end_date': '2026-12-26T18:29:59Z',
    });

void main() {
  late FakeService service;
  late FakeRemote remote;
  late MemoryStore store;
  late DateTime now;
  late AppIconManager manager;

  setUp(() {
    service = FakeService();
    remote = FakeRemote();
    store = MemoryStore();
    now = DateTime.utc(2026, 12, 25, 12);
    manager = AppIconManager(
      service: service,
      remote: remote,
      store: store,
      clock: () => now,
      applyOnlyInBackground: false,
    );
  });

  AppIconRemoteValues on() => AppIconRemoteValues(enabled: true, rawConfig: christmasConfig());

  test('APPICON-U20 switches to the event icon and stores it after success', () async {
    remote.cached = on();
    expect(await manager.sync(), AppIconSyncOutcome.changed);
    expect(service.calls, ['christmas']);
    expect(store.data[AppIconConstants.storeLastApplied], 'christmas');
  });

  test('APPICON-U21 is idempotent: no native call when already active', () async {
    remote.cached = on();
    service.current = 'christmas';
    expect(await manager.sync(), AppIconSyncOutcome.alreadyActive);
    expect(service.calls, isEmpty);
  });

  test('APPICON-U22 restores the default after the event ends', () async {
    remote.cached = on();
    service.current = 'christmas';
    now = DateTime.utc(2026, 12, 27);
    expect(await manager.sync(), AppIconSyncOutcome.changed);
    expect(service.calls, ['default']);
  });

  test('APPICON-U55 v2 schedule: one published config walks through the whole season offline', () async {
    remote.cached = AppIconRemoteValues(
      enabled: true,
      rawConfig: jsonEncode({
        'schema_version': 2,
        'enabled': true,
        'default_icon': 'default',
        'events': [
          {
            'icon': 'christmas',
            'start_date': '2026-12-23T18:30:00Z',
            'end_date': '2026-12-26T18:29:59Z'
          },
          {
            'icon': 'new_year_eve',
            'start_date': '2026-12-30T18:30:00Z',
            'end_date': '2026-12-31T18:30:00Z'
          },
          {'icon': 'new_year', 'start_date': '2026-12-31T18:30:00Z', 'end_date': '2027-01-07T18:29:59Z'},
        ],
      }),
    );
    // No network for the whole season: the schedule downloaded once is enough.
    remote.fetchError = Exception('offline');
    for (final step in <(DateTime, String)>[
      (DateTime.utc(2026, 12, 25), 'christmas'),
      (DateTime.utc(2026, 12, 28), 'default'),
      (DateTime.utc(2026, 12, 31, 12), 'new_year_eve'),
      (DateTime.utc(2026, 12, 31, 18, 30), 'new_year'),
      (DateTime.utc(2027, 1, 8), 'default'),
    ]) {
      now = step.$1;
      await manager.sync();
      expect(service.current, step.$2, reason: '${step.$1}');
    }
    expect(service.calls, ['christmas', 'default', 'new_year_eve', 'new_year', 'default']);
  });

  test('APPICON-U23 concurrent syncs share one run', () async {
    remote.cached = on();
    service.gate = Completer<void>();
    final a = manager.sync();
    final b = manager.sync();
    expect(identical(a, b), isTrue);
    service.gate!.complete();
    await Future.wait([a, b]);
    expect(service.calls, ['christmas']);
  });

  test('APPICON-U24 failure is stored and not retried within the back-off', () async {
    remote.cached = on();
    service.onChange = (_) => const AppIconFailed('NATIVE_FAILURE', 'boom');
    expect(await manager.sync(), AppIconSyncOutcome.failed);
    expect(store.data[AppIconConstants.storeLastApplied], isNull);
    expect(store.data[AppIconConstants.storeFailedTarget], 'christmas');

    now = now.add(const Duration(hours: 1));
    expect(await manager.sync(), AppIconSyncOutcome.skippedAfterFailure);
    expect(service.calls, ['christmas']);

    now = now.add(AppIconConstants.failureBackoff);
    service.onChange = null;
    expect(await manager.sync(), AppIconSyncOutcome.changed);
    expect(store.data[AppIconConstants.storeFailedTarget], isNull);
  });

  test('APPICON-U25 deferred (iOS not active) is not recorded as a failure', () async {
    remote.cached = on();
    service.onChange = (_) => const AppIconDeferred('APP_NOT_ACTIVE');
    expect(await manager.sync(), AppIconSyncOutcome.deferred);
    expect(store.data[AppIconConstants.storeFailedTarget], isNull);
    service.onChange = null;
    expect(await manager.sync(), AppIconSyncOutcome.changed);
  });

  test('APPICON-U26 unsupported platform makes no change', () async {
    remote.cached = on();
    service.current = null;
    expect(await manager.sync(), AppIconSyncOutcome.unsupported);
    expect(service.calls, isEmpty);
  });

  test('APPICON-U27 fetch is throttled to once per 12 h', () async {
    await manager.sync();
    await manager.sync();
    expect(remote.fetches, 1);
    now = now.add(AppIconConstants.fetchThrottle);
    await manager.sync();
    expect(remote.fetches, 2);
  });

  test('APPICON-U28 fetched values are applied in the same sync', () async {
    remote.afterFetch = on();
    expect(await manager.sync(), AppIconSyncOutcome.changed);
    expect(service.current, 'christmas');
  });

  test('APPICON-U29 offline: fetch error keeps cached values and is throttled', () async {
    remote.cached = on();
    remote.fetchError = Exception('offline');
    expect(await manager.sync(), AppIconSyncOutcome.changed);
    await manager.sync();
    expect(remote.fetches, 1);
  });

  test('APPICON-U30 unexpected errors are caught', () async {
    final m =
        AppIconManager(service: _ThrowingService(), remote: remote, store: store, clock: () => now);
    expect(await m.sync(), AppIconSyncOutcome.error);
  });

  group('Android: apply only in background', () {
    late bool foreground;
    late AppIconManager android;

    setUp(() {
      foreground = true;
      android = AppIconManager(
        service: service,
        remote: remote,
        store: store,
        clock: () => now,
        applyOnlyInBackground: true,
        isForeground: () => foreground,
      );
    });

    test('APPICON-U32 in foreground the switch waits, nothing stored', () async {
      remote.cached = on();
      expect(await android.sync(), AppIconSyncOutcome.deferred);
      expect(service.calls, isEmpty);
      expect(store.data[AppIconConstants.storeLastApplied], isNull);
      expect(store.data[AppIconConstants.storeFailedTarget], isNull);
    });

    test('APPICON-U33 going to background applies the pending switch', () async {
      remote.cached = on();
      await android.sync();
      foreground = false;
      android.didChangeAppLifecycleState(AppLifecycleState.paused);
      await pumpEventQueue();
      expect(service.calls, ['christmas']);
      expect(store.data[AppIconConstants.storeLastApplied], 'christmas');
    });

    test('APPICON-U34 pause during a running sync still applies afterwards', () async {
      remote.cached = on();
      final first = android.sync();
      foreground = false;
      android.didChangeAppLifecycleState(AppLifecycleState.paused);
      // Whichever sync sees the background applies; the chained one then finds it
      // already active. Exactly one native switch either way.
      expect(await first, isIn([AppIconSyncOutcome.deferred, AppIconSyncOutcome.changed]));
      await pumpEventQueue();
      expect(service.calls, ['christmas']);
      expect(store.data[AppIconConstants.storeLastApplied], 'christmas');
    });

    test('APPICON-U35 already-active check needs no background', () async {
      remote.cached = on();
      service.current = 'christmas';
      expect(await android.sync(), AppIconSyncOutcome.alreadyActive);
    });
  });

  test('APPICON-U31 icon missing natively falls back to default', () async {
    remote.cached = on();
    service.supported = {'default'};
    expect(await manager.sync(), AppIconSyncOutcome.alreadyActive);
    expect(service.calls, isEmpty);
  });
}

class _ThrowingService extends FakeService {
  @override
  Future<Set<String>> getSupportedIcons() => throw StateError('boom');
}
