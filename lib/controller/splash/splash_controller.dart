import 'dart:developer';

import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class SplashController extends GetxController implements GetxService {
  Location location = new Location();
  @override
  void onInit() async {
    super.onInit();

    await Future.delayed(Duration(seconds: 3));

    final token = box.read(BoxKeys.token);
    log('Token: ${token ?? "No Token"}');

    final (permissionGranted, serviceEnabled) = await (
      location.hasPermission(),
      location.serviceEnabled(),
    ).wait;

    log('Permission: $permissionGranted, Service Enabled: $serviceEnabled');

    final route =
        (permissionGranted != PermissionStatus.granted || !serviceEnabled)
            ? AppRoutes.getLocation()
            : (token?.isEmpty ?? true)
                ? AppRoutes.getSignInRoute()
                : AppRoutes.getHome();

    final currentRoute = Get.currentRoute;
    if (currentRoute != route) {
      log('Navigating to: $route');
      Get.offAllNamed(route);
    }
  }

  Future<void> requestLocPermission() async {
    if (!await location.serviceEnabled()) {
      if (!await location.requestService()) {
        return;
      }
    }

    var permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
    }

    if (permissionGranted == PermissionStatus.granted) {
      final token = box.read(BoxKeys.token);
      final route = (token?.isEmpty ?? true)
          ? AppRoutes.getSignInRoute()
          : AppRoutes.getHome();
      Get.offAllNamed(route);
    }
  }
}
