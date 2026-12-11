import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/core/app_icon/app_icon_config.dart';
import 'package:waiver_user/core/app_icon/app_icon_registry.dart';

void main() {
  final registry = AppIconRegistry.bundled();
  final now = DateTime.utc(2026, 12, 25, 12);

  String cfg({
    Object? schema = 1,
    Object? enabled = true,
    Object? defaultIcon = 'default',
    Object? active = 'christmas',
    Object? start = '2026-12-23T18:30:00Z',
    Object? end = '2026-12-26T18:29:59Z',
  }) =>
      jsonEncode({
        'schema_version': schema,
        'enabled': enabled,
        'default_icon': defaultIcon,
        'active_icon': active,
        'start_date': start,
        'end_date': end,
      });

  AppIconDecision resolve(String? raw, {bool flag = true, DateTime? at}) => AppIconConfig.resolve(
        globalEnabled: flag,
        rawConfig: raw,
        nowUtc: at ?? now,
        registry: registry,
      );

  group('AppIconConfig.resolve', () {
    test('APPICON-U01 active event returns its icon', () {
      final d = resolve(cfg());
      expect(d.iconId, 'christmas');
      expect(d.reason, AppIconDecisionReason.eventActive);
    });

    test('APPICON-U02 global flag off returns default', () {
      expect(resolve(cfg(), flag: false).reason, AppIconDecisionReason.globallyDisabled);
      expect(resolve(cfg(), flag: false).iconId, 'default');
    });

    test('APPICON-U03 missing or blank config returns default', () {
      expect(resolve(null).reason, AppIconDecisionReason.configMissing);
      expect(resolve('  ').reason, AppIconDecisionReason.configMissing);
    });

    test('APPICON-U04 malformed JSON and wrong types return default', () {
      for (final raw in [
        '{',
        '[]',
        '"x"',
        cfg(schema: '1'),
        cfg(enabled: 'yes'),
        cfg(active: 3),
        cfg(start: 5)
      ]) {
        final d = resolve(raw);
        expect(d.reason, AppIconDecisionReason.configMalformed, reason: raw);
        expect(d.iconId, 'default');
      }
    });

    test('APPICON-U05 oversized config is rejected', () {
      final big = cfg().replaceFirst('}', ',"pad":"${'x' * 9000}"}');
      expect(resolve(big).reason, AppIconDecisionReason.configMalformed);
    });

    test('APPICON-U06 unsupported schema version returns default', () {
      expect(resolve(cfg(schema: 3)).reason, AppIconDecisionReason.unsupportedSchema);
      expect(resolve(cfg(schema: 3)).iconId, 'default');
      expect(resolve(cfg(schema: 0)).reason, AppIconDecisionReason.unsupportedSchema);
    });

    test('APPICON-U07 config disabled returns default', () {
      expect(resolve(cfg(enabled: false)).reason, AppIconDecisionReason.configDisabled);
      expect(resolve(cfg(enabled: null)).reason, AppIconDecisionReason.configDisabled);
    });

    test('APPICON-U08 unknown active icon returns default', () {
      final d = resolve(cfg(active: 'easter'));
      expect(d.reason, AppIconDecisionReason.unknownIcon);
      expect(d.iconId, 'default');
    });

    test('APPICON-U09 known default_icon is used outside the event', () {
      final d = resolve(cfg(defaultIcon: 'new_year', active: 'easter'));
      expect(d.iconId, 'new_year');
      expect(resolve(cfg(defaultIcon: 'bogus', enabled: false)).iconId, 'default');
    });

    test('APPICON-U10 invalid dates return default', () {
      for (final raw in [
        cfg(start: null),
        cfg(end: 'not a date'),
        cfg(start: '2026-12-23T18:30:00'), // no zone: rejected
        cfg(start: '2026-12-23T18:30:00+05:30'), // non-UTC offset: rejected
        cfg(start: '2026-12-27T00:00:00Z'), // start after end
        cfg(start: '2026-12-26T18:29:59Z'), // start == end
      ]) {
        expect(resolve(raw).reason, AppIconDecisionReason.invalidDates, reason: raw);
        expect(resolve(raw).iconId, 'default');
      }
    });

    test('APPICON-U11 before start and after end return default', () {
      expect(resolve(cfg(), at: DateTime.utc(2026, 12, 23, 18, 29, 59)).reason,
          AppIconDecisionReason.notStarted);
      expect(
          resolve(cfg(), at: DateTime.utc(2026, 12, 26, 18, 30)).reason, AppIconDecisionReason.expired);
    });

    test('APPICON-U12 window bounds are inclusive', () {
      expect(resolve(cfg(), at: DateTime.utc(2026, 12, 23, 18, 30)).iconId, 'christmas');
      expect(resolve(cfg(), at: DateTime.utc(2026, 12, 26, 18, 29, 59)).iconId, 'christmas');
    });

    test('APPICON-U13 local-time clock is compared in UTC', () {
      final local = DateTime.utc(2026, 12, 25, 12).toLocal();
      expect(resolve(cfg(), at: local).iconId, 'christmas');
    });

    test('APPICON-U14 lowercase z and +00:00 are accepted', () {
      expect(resolve(cfg(start: '2026-12-23T18:30:00z', end: '2026-12-26T18:29:59+00:00')).iconId,
          'christmas');
    });

    test('APPICON-U15 icon missing from native registry falls back', () {
      final d = AppIconConfig.resolve(
        globalEnabled: true,
        rawConfig: cfg(),
        nowUtc: now,
        registry: registry.restrictTo(const ['new_year']),
      );
      expect(d.iconId, 'default');
      expect(d.reason, AppIconDecisionReason.unknownIcon);
    });
  });

  group('AppIconConfig.resolve schema v2 (list of events)', () {
    // The 2026-27 season as recommended in the Firebase setup guide. New Year's
    // Eve ends exactly when New Year starts, so there is no gap at midnight IST.
    Map<String, Object?> ev(Object? icon, Object? start, Object? end) =>
        {'icon': icon, 'start_date': start, 'end_date': end};
    final season = [
      ev('christmas', '2026-12-23T18:30:00Z', '2026-12-26T18:29:59Z'),
      ev('new_year_eve', '2026-12-30T18:30:00Z', '2026-12-31T18:30:00Z'),
      ev('new_year', '2026-12-31T18:30:00Z', '2027-01-07T18:29:59Z'),
    ];

    String v2({Object? events, Object? enabled = true, Object? defaultIcon = 'default'}) => jsonEncode({
          'schema_version': 2,
          'enabled': enabled,
          'default_icon': defaultIcon,
          'events': events ?? season,
        });

    test('APPICON-U46 each event shows its icon at the right time, normal icon between', () {
      final cases = <DateTime, String>{
        DateTime.utc(2026, 12, 23, 18, 29, 59): 'default', // just before Christmas
        DateTime.utc(2026, 12, 23, 18, 30): 'christmas',
        DateTime.utc(2026, 12, 26, 18, 29, 59): 'christmas',
        DateTime.utc(2026, 12, 26, 18, 30): 'default', // between events
        DateTime.utc(2026, 12, 30, 18, 30): 'new_year_eve',
        DateTime.utc(2026, 12, 31, 18, 29, 59): 'new_year_eve',
        DateTime.utc(2027, 1, 7, 18, 29, 59): 'new_year',
        DateTime.utc(2027, 1, 7, 18, 30): 'default', // season over
      };
      cases.forEach((at, icon) => expect(resolve(v2(), at: at).iconId, icon, reason: '$at'));
    });

    test('APPICON-U47 back-to-back events: next event takes over exactly at its start', () {
      // 00:00:00 IST on 1 Jan: both windows include this instant; the later start wins.
      final midnight = DateTime.utc(2026, 12, 31, 18, 30);
      expect(resolve(v2(), at: midnight).iconId, 'new_year');
      expect(
          resolve(v2(), at: midnight.subtract(const Duration(milliseconds: 1))).iconId, 'new_year_eve');
    });

    test('APPICON-U48 overlap: the event that started last wins; ties keep list order', () {
      final overlapping = [
        ev('new_year', '2026-12-01T00:00:00Z', '2027-01-31T00:00:00Z'), // long background event
        ev('christmas', '2026-12-24T00:00:00Z', '2026-12-26T00:00:00Z'),
      ];
      expect(resolve(v2(events: overlapping), at: DateTime.utc(2026, 12, 25)).iconId, 'christmas');
      expect(resolve(v2(events: overlapping), at: DateTime.utc(2026, 12, 27)).iconId, 'new_year');
      final tie = [
        ev('new_year_eve', '2026-12-24T00:00:00Z', '2026-12-26T00:00:00Z'),
        ev('christmas', '2026-12-24T00:00:00Z', '2026-12-26T00:00:00Z'),
      ];
      expect(resolve(v2(events: tie), at: DateTime.utc(2026, 12, 25)).iconId, 'new_year_eve');
    });

    test('APPICON-U49 reasons: notStarted before and between, expired after the last', () {
      expect(resolve(v2(), at: DateTime.utc(2026, 12, 1)).reason, AppIconDecisionReason.notStarted);
      expect(resolve(v2(), at: DateTime.utc(2026, 12, 28)).reason, AppIconDecisionReason.notStarted);
      expect(resolve(v2(), at: DateTime.utc(2027, 2, 1)).reason, AppIconDecisionReason.expired);
      expect(resolve(v2(), at: DateTime.utc(2026, 12, 25)).reason, AppIconDecisionReason.eventActive);
    });

    test('APPICON-U50 unknown icons are skipped, the rest still work (older app versions)', () {
      final withFuture = [ev('ramadan', '2026-12-24T00:00:00Z', '2026-12-26T00:00:00Z'), ...season];
      final d = resolve(v2(events: withFuture), at: DateTime.utc(2026, 12, 25));
      expect(d.iconId, 'christmas');
      expect(d.skippedUnknownEvents, 1);
      final onlyUnknown = [ev('ramadan', '2026-12-24T00:00:00Z', '2026-12-26T00:00:00Z')];
      expect(resolve(v2(events: onlyUnknown)).reason, AppIconDecisionReason.unknownIcon);
      expect(resolve(v2(events: onlyUnknown)).iconId, 'default');
    });

    test('APPICON-U51 a bad date anywhere rejects the whole schedule', () {
      for (final bad in [
        ev('new_year', '2026-12-31T18:30:00', '2027-01-07T18:29:59Z'), // no zone
        ev('new_year', '2027-01-07T18:29:59Z', '2026-12-31T18:30:00Z'), // start after end
        ev('new_year', null, '2027-01-07T18:29:59Z'), // missing
      ]) {
        final d = resolve(v2(events: [season[0], bad]), at: DateTime.utc(2026, 12, 25));
        expect(d.reason, AppIconDecisionReason.invalidDates, reason: '$bad');
        expect(d.iconId, 'default');
      }
    });

    test('APPICON-U52 malformed list or entries return default', () {
      final tooMany =
          List.generate(21, (i) => ev('christmas', '2026-12-23T18:30:00Z', '2026-12-26T18:29:59Z'));
      for (final events in <Object>[
        <Object>[], // empty
        'christmas', // not a list
        tooMany,
        ['christmas'], // entry not an object
        [ev(5, '2026-12-23T18:30:00Z', '2026-12-26T18:29:59Z')], // icon wrong type
        [ev('christmas', 1, '2026-12-26T18:29:59Z')], // date wrong type
      ]) {
        expect(resolve(v2(events: events)).reason, AppIconDecisionReason.configMalformed,
            reason: '$events');
      }
      // A v2 config without "events" is malformed too.
      expect(resolve(jsonEncode({'schema_version': 2, 'enabled': true})).reason,
          AppIconDecisionReason.configMalformed);
    });

    test('APPICON-U53 enabled, default_icon and the global flag work as in v1', () {
      expect(resolve(v2(enabled: false)).reason, AppIconDecisionReason.configDisabled);
      expect(resolve(v2(), flag: false).reason, AppIconDecisionReason.globallyDisabled);
      expect(resolve(v2(defaultIcon: 'new_year'), at: DateTime.utc(2026, 12, 28)).iconId, 'new_year');
      expect(resolve(v2(), at: DateTime.utc(2026, 12, 25, 12).toLocal()).iconId, 'christmas');
    });

    test('APPICON-U54 a full 20-event pretty-printed schedule fits the size cap', () {
      final twenty =
          List.generate(20, (i) => ev('christmas', '2026-12-23T18:30:00Z', '2026-12-26T18:29:59Z'));
      final pretty = const JsonEncoder.withIndent('    ').convert({
        'schema_version': 2,
        'enabled': true,
        'default_icon': 'default',
        'events': twenty,
      });
      expect(resolve(pretty).iconId, 'christmas');
    });
  });

  group('AppIconRegistry', () {
    test('APPICON-U16 bundled ids and restrictTo keeps default', () {
      expect(registry.ids, {'default', 'christmas', 'new_year_eve', 'new_year'});
      expect(registry.isKnown(null), isFalse);
      expect(registry.restrictTo(const []).ids, {'default'});
      expect(registry.restrictTo(const ['christmas', 'other']).ids, {'default', 'christmas'});
    });
  });
}
