/// Constants shared by the dynamic app icon module.
///
/// Remote Config keys and the channel name are a contract with Firebase Console and
/// with the native code in `MainActivity.kt` / `AppDelegate.swift`; change them only
/// together with those.
library;

/// Constants for dynamic launcher-icon switching.
abstract final class AppIconConstants {
  /// MethodChannel shared with Android (`DynamicIconHandler.kt`) and iOS
  /// (`DynamicIconHandler.swift`).
  static const String channelName = 'com.waiver.client/dynamic_icon';

  /// Remote Config boolean: master switch. Missing means false.
  static const String remoteEnabledKey = 'dynamic_app_icon_enabled';

  /// Remote Config JSON string with the event schedule. See `AppIconConfig`.
  static const String remoteConfigKey = 'dynamic_app_icon_config';

  /// Schemas this build understands: v1 (one event) and v2 (a list of events).
  /// Other versions fall back to the default icon, so a future schema can't be
  /// misread by this build.
  static const Set<int> supportedSchemaVersions = {1, 2};

  /// Larger values are rejected before JSON decoding. A v1 config is ~200 bytes; a
  /// v2 config with [maxEvents] pretty-printed events stays well under this.
  static const int maxConfigLength = 8192;

  /// Most events a v2 config may list (about a year of festivals).
  static const int maxEvents = 20;

  /// Logical id of the primary icon on both platforms.
  static const String defaultIconId = 'default';

  /// Minimum time between this module's own Remote Config fetches. The home screen
  /// also fetches; values it activates are picked up on the next sync.
  static const Duration fetchThrottle = Duration(hours: 12);

  /// A fetch that takes longer is abandoned; cached values stay in use.
  static const Duration fetchTimeout = Duration(seconds: 10);

  /// After a failed switch, the same target is not tried again for this long.
  static const Duration failureBackoff = Duration(hours: 24);

  /// Name passed to `dart:developer` `log`.
  static const String logName = 'AppIcon';

  /// GetStorage keys (module-private, prefixed to avoid clashing with `BoxKeys`).
  static const String storeLastFetchMs = 'app_icon.last_fetch_ms';
  static const String storeLastApplied = 'app_icon.last_applied';
  static const String storeFailedTarget = 'app_icon.failed_target';
  static const String storeFailedAtMs = 'app_icon.failed_at_ms';
}
