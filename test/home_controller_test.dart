import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';

void main() {
  late HomeController homeController;

  setUp(() {
    homeController = HomeController(
      parser: HomeParser(apiService: ApiServices(appBaseUrl: "")),
    );
  });

  group('HomeController Polyline and Location Edge Cases test', () {
    test('calculateDistanceMeters returns correct distance in meters', () {
      // Kochi to Edappally distance roughly
      double dist = homeController.calculateDistanceMeters(9.9816, 76.2999, 10.0150, 76.3418);
      // Tolerance of 100 meters since approximation difference
      expect(dist, closeTo(5950, 100));
    });

    test('hasDeviated accurately checks threshold against route coordinates', () {
      final route = <LatLng>[
        const LatLng(9.9816, 76.2999),
        const LatLng(9.9850, 76.3050),
        const LatLng(9.9900, 76.3100),
      ];

      // Exact location match
      final current1 = const LatLng(9.9850, 76.3050);
      expect(homeController.hasDeviated(current1, route, thresholdMeters: 50), false);

      // Location clearly deviated
      final current2 = const LatLng(10.0150, 76.3418);
      expect(homeController.hasDeviated(current2, route, thresholdMeters: 50), true);
    });

    test('trimPolyline enforces lookahead limits so returning loops are not matched instantly', () {
      final route = <LatLng>[
        const LatLng(0.0001, 0.0001),
        const LatLng(0.0002, 0.0002),
        const LatLng(0.0003, 0.0003),
        const LatLng(0.0004, 0.0004),
        const LatLng(0.0005, 0.0005),
        const LatLng(0.0006, 0.0006),
      ];
      // Simulate a long drive away from start
      for (int i = 7; i <= 50; i++) {
        route.add(LatLng(0.0006 + i * 0.0001, 0.0006));
      }
      // Route loops back to the exact start area
      route.add(const LatLng(0.00015, 0.00015));

      homeController.polyLines.value = route.toList();

      // Given current location is just slightly beyond start
      final current = const LatLng(0.00021, 0.00021);

      homeController.trimPolyline(current);

      // The algorithm should trim only the first element, evaluating indices up to 20,
      // ignoring the 'perfect' match at the end.
      expect(homeController.polyLines.length, equals(route.length - 1));
    });
  });
}
