import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';

import 'app_icon_constants.dart';

/// The two Remote Config values this module reads.
class AppIconRemoteValues {
  /// Creates a snapshot.
  const AppIconRemoteValues({required this.enabled, required this.rawConfig});

  /// `dynamic_app_icon_enabled`.
  final bool enabled;

  /// `dynamic_app_icon_config`, or null if missing.
  final String? rawConfig;

  @override
  bool operator ==(Object other) =>
      other is AppIconRemoteValues && other.enabled == enabled && other.rawConfig == rawConfig;

  @override
  int get hashCode => Object.hash(enabled, rawConfig);
}

/// Port to Remote Config. Implemented over Firebase in the app and by fakes in
/// tests.
abstract interface class AppIconRemoteSource {
  /// Values already activated on this device (offline-safe, never waits on the
  /// network). Never throws.
  AppIconRemoteValues readCached();

  /// Fetches and activates new values. Throttling is the caller's job. May throw
  /// (network, timeout after [AppIconConstants.fetchTimeout]); the manager
  /// catches it and keeps the cached values.
  Future<void> refresh();
}

/// [AppIconRemoteSource] over the shared [FirebaseRemoteConfig] instance.
///
/// Deliberately never calls `setConfigSettings` or `setDefaults`: the instance is
/// shared with the home screen's `force_update` check, and changing its settings
/// would change that feature. Missing keys simply read as false / empty.
class FirebaseAppIconRemoteSource implements AppIconRemoteSource {
  /// Creates the source. [remoteConfig] is injectable for tests.
  FirebaseAppIconRemoteSource({FirebaseRemoteConfig? remoteConfig}) : _injected = remoteConfig;

  final FirebaseRemoteConfig? _injected;

  // Resolved lazily so constructing the source can never throw before Firebase
  // is ready.
  FirebaseRemoteConfig get _rc => _injected ?? FirebaseRemoteConfig.instance;

  @override
  AppIconRemoteValues readCached() {
    final enabledValue = _rc.getValue(AppIconConstants.remoteEnabledKey);
    final configValue = _rc.getValue(AppIconConstants.remoteConfigKey);
    final raw = configValue.source == ValueSource.valueStatic ? null : configValue.asString();
    return AppIconRemoteValues(
      enabled: enabledValue.source != ValueSource.valueStatic && enabledValue.asBool(),
      rawConfig: (raw == null || raw.isEmpty) ? null : raw,
    );
  }

  @override
  Future<void> refresh() async {
    await _rc.fetchAndActivate().timeout(AppIconConstants.fetchTimeout);
  }
}
