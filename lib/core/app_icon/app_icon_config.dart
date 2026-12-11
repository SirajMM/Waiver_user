import 'dart:convert';

import 'app_icon_constants.dart';
import 'app_icon_event.dart';
import 'app_icon_registry.dart';

/// Why [AppIconConfig.resolve] chose its icon. Logged on every sync so support can
/// see why a device shows the icon it does.
enum AppIconDecisionReason {
  /// `dynamic_app_icon_enabled` is false or missing.
  globallyDisabled,

  /// `dynamic_app_icon_config` is missing or empty.
  configMissing,

  /// The JSON is too long, not an object, or has fields of the wrong type.
  configMalformed,

  /// `schema_version` is not one this build understands.
  unsupportedSchema,

  /// The config's own `enabled` is false.
  configDisabled,

  /// `active_icon` is not bundled in this build.
  unknownIcon,

  /// A date is missing, unparsable, not UTC, or start is not before end.
  invalidDates,

  /// The event has not started yet.
  notStarted,

  /// The event has ended.
  expired,

  /// The event is running; its icon applies.
  eventActive,
}

/// The icon to show and why.
class AppIconDecision {
  /// Creates a decision.
  const AppIconDecision(this.iconId, this.reason);

  /// Logical id of the icon that should be active.
  final String iconId;

  /// Why this icon was chosen.
  final AppIconDecisionReason reason;

  @override
  String toString() => 'AppIconDecision($iconId, ${reason.name})';
}

/// Parsed `dynamic_app_icon_config` (schema v1).
///
/// ```json
/// {
///   "schema_version": 1,
///   "enabled": true,
///   "default_icon": "default",
///   "active_icon": "christmas",
///   "start_date": "2026-12-23T18:30:00Z",
///   "end_date": "2026-12-26T18:29:59Z"
/// }
/// ```
class AppIconConfig {
  /// Creates a parsed config. Use [AppIconConfig.parse] for raw JSON.
  const AppIconConfig({
    required this.schemaVersion,
    required this.enabled,
    required this.defaultIcon,
    required this.activeIcon,
    required this.start,
    required this.end,
  });

  /// Schema version from the JSON.
  final int schemaVersion;

  /// The config's own switch.
  final bool enabled;

  /// Icon to use outside the event; may be null (means the registry default).
  final String? defaultIcon;

  /// Icon to show during the event.
  final String? activeIcon;

  /// Event start, UTC, or null if missing/invalid.
  final DateTime? start;

  /// Event end, UTC, or null if missing/invalid.
  final DateTime? end;

  /// Parses [raw]. Returns null if it is too long, not a JSON object, or has
  /// fields of the wrong type. Never throws.
  static AppIconConfig? parse(String raw) {
    if (raw.length > AppIconConstants.maxConfigLength) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;

    final schema = decoded['schema_version'];
    final enabled = decoded['enabled'];
    final defaultIcon = decoded['default_icon'];
    final activeIcon = decoded['active_icon'];
    final start = decoded['start_date'];
    final end = decoded['end_date'];

    if (schema is! int) return null;
    if (enabled != null && enabled is! bool) return null;
    if (defaultIcon != null && defaultIcon is! String) return null;
    if (activeIcon != null && activeIcon is! String) return null;
    if (start != null && start is! String) return null;
    if (end != null && end is! String) return null;

    return AppIconConfig(
      schemaVersion: schema,
      enabled: (enabled as bool?) ?? false,
      defaultIcon: defaultIcon as String?,
      activeIcon: activeIcon as String?,
      start: _parseUtc(start as String?),
      end: _parseUtc(end as String?),
    );
  }

  /// Accepts only ISO-8601 with an explicit UTC marker (`Z` or `+00:00`), so a
  /// date typed without a zone is rejected instead of being read in device time.
  static DateTime? _parseUtc(String? value) {
    if (value == null || value.length > 40) return null;
    final trimmed = value.trim();
    final hasUtcMarker = trimmed.endsWith('Z') || trimmed.endsWith('z') || trimmed.endsWith('+00:00');
    if (!hasUtcMarker) return null;
    final parsed = DateTime.tryParse(trimmed);
    return parsed?.toUtc();
  }

  /// Decides which icon should be active.
  ///
  /// Pure: depends only on its arguments, so it is fully unit-tested. Every
  /// problem falls back to the registry default.
  static AppIconDecision resolve({
    required bool globalEnabled,
    required String? rawConfig,
    required DateTime nowUtc,
    required AppIconRegistry registry,
  }) {
    final fallback = registry.defaultId;
    if (!globalEnabled) {
      return AppIconDecision(fallback, AppIconDecisionReason.globallyDisabled);
    }
    if (rawConfig == null || rawConfig.trim().isEmpty) {
      return AppIconDecision(fallback, AppIconDecisionReason.configMissing);
    }
    final config = parse(rawConfig);
    if (config == null) {
      return AppIconDecision(fallback, AppIconDecisionReason.configMalformed);
    }
    if (config.schemaVersion != AppIconConstants.supportedSchemaVersion) {
      return AppIconDecision(fallback, AppIconDecisionReason.unsupportedSchema);
    }

    // Outside the event, a known default_icon wins over the registry default.
    final offEventIcon = registry.isKnown(config.defaultIcon) ? config.defaultIcon! : fallback;

    if (!config.enabled) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.configDisabled);
    }
    if (!registry.isKnown(config.activeIcon)) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.unknownIcon);
    }
    final start = config.start;
    final end = config.end;
    if (start == null || end == null || !start.isBefore(end)) {
      return AppIconDecision(fallback, AppIconDecisionReason.invalidDates);
    }

    final event = AppIconEvent(iconId: config.activeIcon!, start: start, end: end);
    final now = nowUtc.toUtc();
    if (now.isBefore(event.startUtc)) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.notStarted);
    }
    if (now.isAfter(event.endUtc)) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.expired);
    }
    return AppIconDecision(event.iconId, AppIconDecisionReason.eventActive);
  }
}
