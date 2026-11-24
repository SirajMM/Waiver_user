import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/backend/model/plan_ride/geo_coding_model.dart';
import 'package:waiver_user/core/constrains/service_area.dart';

Map<String, dynamic> _geocodeResult({List<Map<String, dynamic>>? components}) =>
    {
      'formatted_address': 'x',
      'place_id': 'pid',
      'geometry': {
        'location': {'lat': 10.0, 'lng': 76.0}
      },
      if (components != null) 'address_components': components,
    };

Map<String, dynamic> _component(String name, List<String> types) =>
    {'long_name': name, 'short_name': name, 'types': types};

void main() {
  group('ServiceArea.isStateAllowed (exact check on selection)', () {
    test('allows all 4 regions as Google names them', () {
      // 'Keralam' is what Google Geocoding returns today (verified against the live API).
      for (final s in [
        'Kerala',
        'Keralam',
        'Tamil Nadu',
        'Karnataka',
        'Puducherry'
      ]) {
        expect(ServiceArea.isStateAllowed(s), isTrue, reason: s);
      }
    });

    test('ignores case and surrounding spaces, accepts common aliases', () {
      expect(ServiceArea.isStateAllowed(' kerala '), isTrue);
      expect(ServiceArea.isStateAllowed('TAMIL NADU'), isTrue);
      expect(ServiceArea.isStateAllowed('Tamilnadu'), isTrue);
      expect(ServiceArea.isStateAllowed('Pondicherry'), isTrue);
    });

    test('rejects neighbouring states and missing state', () {
      for (final s in [
        'Goa',
        'Andhra Pradesh',
        'Telangana',
        'Maharashtra',
        'Lakshadweep',
        'Delhi',
        '',
        null,
      ]) {
        expect(ServiceArea.isStateAllowed(s), isFalse, reason: '$s');
      }
    });

    test('does not match partial names', () {
      expect(ServiceArea.isStateAllowed('Kerala House'), isFalse);
      expect(ServiceArea.isStateAllowed('Nadu'), isFalse);
    });
  });

  group('ServiceArea.isPredictionAllowed (lenient list filter)', () {
    test('keeps suggestions naming an allowed state', () {
      expect(ServiceArea.isPredictionAllowed(['Kasaragod', 'Kerala', 'India']),
          isTrue);
      expect(ServiceArea.isPredictionAllowed(['Kasaragod', 'Keralam', 'India']),
          isTrue);
      expect(
          ServiceArea.isPredictionAllowed(
              ['T Nagar', 'Chennai', 'Tamil Nadu', 'India']),
          isTrue);
      expect(ServiceArea.isPredictionAllowed(['Bidar', 'Karnataka', 'India']),
          isTrue);
      expect(ServiceArea.isPredictionAllowed(['Mahe', 'Puducherry', 'India']),
          isTrue);
    });

    test('keeps suggestions with no state (shops/landmarks): the old bug', () {
      expect(
          ServiceArea.isPredictionAllowed(['Lulu Mall', 'Edappally', 'Kochi']),
          isTrue);
      expect(ServiceArea.isPredictionAllowed(['Technopark']), isTrue);
      expect(ServiceArea.isPredictionAllowed(const []), isTrue);
    });

    test('hides suggestions clearly in another state', () {
      expect(
          ServiceArea.isPredictionAllowed(['Panaji', 'Goa', 'India']), isFalse);
      expect(
          ServiceArea.isPredictionAllowed(['Hyderabad', 'Telangana', 'India']),
          isFalse);
      expect(
          ServiceArea.isPredictionAllowed(
              ['Tirupati', 'Andhra Pradesh', 'India']),
          isFalse);
      expect(
          ServiceArea.isPredictionAllowed(['Kolhapur', 'Maharashtra', 'India']),
          isFalse);
    });

    test('allowed state wins over a blocked word elsewhere in the address', () {
      expect(
          ServiceArea.isPredictionAllowed(
              ['Goa', 'Belagavi', 'Karnataka', 'India']),
          isTrue);
    });

    test('a place merely named after a state is not treated as that state', () {
      // "Kerala House" is not the term "Kerala"; no blocked state either, so it is kept and
      // the exact geocode check on selection decides.
      expect(
          ServiceArea.isPredictionAllowed(
              ['Kerala House', 'New Delhi', 'India']),
          isTrue);
      expect(
          ServiceArea.isPredictionAllowed(
              ['Kerala Bhavan', 'Hyderabad', 'Telangana']),
          isFalse);
    });
  });

  group('GeocodingResult.state parsing', () {
    test('reads administrative_area_level_1', () {
      final r = GeocodingResult.fromJson(_geocodeResult(components: [
        _component('Kochi', ['locality', 'political']),
        _component('Ernakulam', ['administrative_area_level_3', 'political']),
        _component('Keralam', ['administrative_area_level_1', 'political']),
        _component('India', ['country', 'political']),
      ]));
      expect(r.state, 'Keralam');
      expect(ServiceArea.isStateAllowed(r.state), isTrue);
    });

    test('null when no state component or no components at all', () {
      expect(
          GeocodingResult.fromJson(_geocodeResult(components: [
            _component('India', ['country', 'political'])
          ])).state,
          isNull);
      expect(GeocodingResult.fromJson(_geocodeResult()).state, isNull);
    });

    test('ZERO_RESULTS response without results key does not crash', () {
      final res = GeoCodingResponse.fromJson({'status': 'ZERO_RESULTS'});
      expect(res.results, isEmpty);
      expect(res.results.firstOrNull, isNull);
    });
  });
}
