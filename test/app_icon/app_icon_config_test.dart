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
      final big = cfg().replaceFirst('}', ',"pad":"${'x' * 5000}"}');
      expect(resolve(big).reason, AppIconDecisionReason.configMalformed);
    });

    test('APPICON-U06 unsupported schema version returns default', () {
      expect(resolve(cfg(schema: 2)).reason, AppIconDecisionReason.unsupportedSchema);
      expect(resolve(cfg(schema: 2)).iconId, 'default');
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

  group('AppIconRegistry', () {
    test('APPICON-U16 bundled ids and restrictTo keeps default', () {
      expect(registry.ids, {'default', 'christmas', 'new_year_eve', 'new_year'});
      expect(registry.isKnown(null), isFalse);
      expect(registry.restrictTo(const []).ids, {'default'});
      expect(registry.restrictTo(const ['christmas', 'other']).ids, {'default', 'christmas'});
    });
  });
}
