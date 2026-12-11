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

  /// The JSON is too long, not an object, has fields of the wrong type, or (v2) an
  /// empty or too long `events` list.
  configMalformed,

  /// `schema_version` is not one this build understands.
  unsupportedSchema,

  /// The config's own `enabled` is false.
  configDisabled,

  /// No event uses an icon bundled in this build.
  unknownIcon,

  /// A date is missing, unparsable, not UTC, or start is not before end.
  invalidDates,

  /// No event is running and at least one is still to come.
  notStarted,

  /// Every event has ended.
  expired,

  /// An event is running; its icon applies.
  eventActive,
}

/// The icon to show and why.
class AppIconDecision {
  /// Creates a decision.
  const AppIconDecision(this.iconId, this.reason, {this.skippedUnknownEvents = 0});

  /// Logical id of the icon that should be active.
  final String iconId;

  /// Why this icon was chosen.
  final AppIconDecisionReason reason;

  /// Events ignored because their icon is not bundled in this build (for example a
  /// newer icon an older app version doesn't have, or a typo in the console).
  final int skippedUnknownEvents;

  @override
  String toString() => skippedUnknownEvents == 0
      ? 'AppIconDecision($iconId, ${reason.name})'
      : 'AppIconDecision($iconId, ${reason.name}, skipped $skippedUnknownEvents unknown-icon event(s))';
}

/// One event as written in the config, before validation against the registry.
typedef AppIconRawEvent = ({String? icon, DateTime? start, DateTime? end});

/// Parsed `dynamic_app_icon_config`.
///
/// Schema v1 holds one event:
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
///
/// Schema v2 holds a whole season, so the console is edited once and every switch
/// happens on time:
///
/// ```json
/// {
///   "schema_version": 2,
///   "enabled": true,
///   "default_icon": "default",
///   "events": [
///     {"icon": "christmas", "start_date": "2026-12-23T18:30:00Z", "end_date": "2026-12-26T18:29:59Z"},
///     {"icon": "new_year_eve", "start_date": "2026-12-30T18:30:00Z", "end_date": "2026-12-31T18:30:00Z"},
///     {"icon": "new_year", "start_date": "2026-12-31T18:30:00Z", "end_date": "2027-01-07T18:29:59Z"}
///   ]
/// }
/// ```
class AppIconConfig {
  /// Creates a parsed config. Use [AppIconConfig.parse] for raw JSON.
  const AppIconConfig({
    required this.schemaVersion,
    required this.enabled,
    required this.defaultIcon,
    required this.events,
  });

  /// Schema version from the JSON.
  final int schemaVersion;

  /// The config's own switch.
  final bool enabled;

  /// Icon to use outside the events; may be null (means the registry default).
  final String? defaultIcon;

  /// The scheduled events: one for v1, one or more for v2. Empty for an
  /// unsupported schema. Dates are UTC, or null if missing/invalid.
  final List<AppIconRawEvent> events;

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

    if (schema is! int) return null;
    if (enabled != null && enabled is! bool) return null;
    if (defaultIcon != null && defaultIcon is! String) return null;

    final List<AppIconRawEvent>? events;
    switch (schema) {
      case 1:
        final single = _parseEvent(decoded, iconKey: 'active_icon');
        events = single == null ? null : [single];
      case 2:
        events = _parseEventList(decoded['events']);
      default:
        // Unknown schema: report it as unsupported rather than malformed.
        events = const [];
    }
    if (events == null) return null;

    return AppIconConfig(
      schemaVersion: schema,
      enabled: (enabled as bool?) ?? false,
      defaultIcon: defaultIcon as String?,
      events: events,
    );
  }

  /// Parses the v2 `events` list. Null if it is not a non-empty list of objects of
  /// at most [AppIconConstants.maxEvents] entries, or an entry has wrong types.
  static List<AppIconRawEvent>? _parseEventList(Object? value) {
    if (value is! List || value.isEmpty || value.length > AppIconConstants.maxEvents) return null;
    final result = <AppIconRawEvent>[];
    for (final item in value) {
      if (item is! Map<String, dynamic>) return null;
      final event = _parseEvent(item, iconKey: 'icon');
      if (event == null) return null;
      result.add(event);
    }
    return result;
  }

  /// Reads one event's icon and dates. Null if a field has the wrong type.
  static AppIconRawEvent? _parseEvent(Map<String, dynamic> map, {required String iconKey}) {
    final icon = map[iconKey];
    final start = map['start_date'];
    final end = map['end_date'];
    if (icon != null && icon is! String) return null;
    if (start != null && start is! String) return null;
    if (end != null && end is! String) return null;
    return (icon: icon as String?, start: _parseUtc(start as String?), end: _parseUtc(end as String?));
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
  ///
  /// Rules for the event list (v1 is a list of one):
  /// - events whose icon is not bundled are skipped, so a schedule that names a
  ///   newer icon still works on older app versions;
  /// - a bad date in any event rejects the whole config, so a typo shows up on the
  ///   first test instead of on the event day;
  /// - when events overlap, the one that started last wins (ties: first in the
  ///   list). Back-to-back events can share a boundary: set `end_date` of one equal
  ///   to `start_date` of the next and the next one takes over exactly on time.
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
    if (!AppIconConstants.supportedSchemaVersions.contains(config.schemaVersion)) {
      return AppIconDecision(fallback, AppIconDecisionReason.unsupportedSchema);
    }

    // Outside the events, a known default_icon wins over the registry default.
    final offEventIcon = registry.isKnown(config.defaultIcon) ? config.defaultIcon! : fallback;

    if (!config.enabled) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.configDisabled);
    }

    final knownRaw = config.events.where((e) => registry.isKnown(e.icon)).toList();
    final skipped = config.events.length - knownRaw.length;
    if (knownRaw.isEmpty) {
      return AppIconDecision(offEventIcon, AppIconDecisionReason.unknownIcon,
          skippedUnknownEvents: skipped);
    }

    for (final e in config.events) {
      final start = e.start;
      final end = e.end;
      if (start == null || end == null || !start.isBefore(end)) {
        return AppIconDecision(fallback, AppIconDecisionReason.invalidDates,
            skippedUnknownEvents: skipped);
      }
    }

    final events = [
      for (final e in knownRaw) AppIconEvent(iconId: e.icon!, start: e.start!, end: e.end!)
    ];
    final now = nowUtc.toUtc();

    AppIconEvent? winner;
    for (final event in events) {
      if (!event.isActiveAt(now)) continue;
      // Strictly later start wins, so on a tie the earlier list entry is kept.
      if (winner == null || event.startUtc.isAfter(winner.startUtc)) winner = event;
    }
    if (winner != null) {
      return AppIconDecision(winner.iconId, AppIconDecisionReason.eventActive,
          skippedUnknownEvents: skipped);
    }

    final anyUpcoming = events.any((e) => now.isBefore(e.startUtc));
    return AppIconDecision(
      offEventIcon,
      anyUpcoming ? AppIconDecisionReason.notStarted : AppIconDecisionReason.expired,
      skippedUnknownEvents: skipped,
    );
  }
}
