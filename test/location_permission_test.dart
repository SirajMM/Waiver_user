import 'package:flutter_test/flutter_test.dart';
import 'package:location/location.dart';
import 'package:waiver_user/controller/location/location_permission_controller.dart';

void main() {
  group('isLocationPermissionGranted', () {
    test('precise permission is usable', () {
      expect(isLocationPermissionGranted(PermissionStatus.granted), isTrue);
    });

    test('iOS 14+ approximate ("Precise Location" off) is usable', () {
      expect(
          isLocationPermissionGranted(PermissionStatus.grantedLimited), isTrue);
    });

    test('denied and denied forever are not usable', () {
      expect(isLocationPermissionGranted(PermissionStatus.denied), isFalse);
      expect(
          isLocationPermissionGranted(PermissionStatus.deniedForever), isFalse);
    });
  });
}
