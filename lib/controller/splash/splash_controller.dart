import 'dart:developer';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class SplashController extends GetxController implements GetxService {
  @override
  void onInit() async {
    super.onInit();
    await Future.delayed(Duration(milliseconds: 500));

    bool isServiceEnabled = await Location().serviceEnabled();

    if (!isServiceEnabled) {
      isServiceEnabled = await Location().requestService();
      if (!isServiceEnabled) {
        print("Location services are disabled.");
        closeApp();
        return;
      }
    }
    AppConstants.locationData = await Location().getLocation().timeout(
          Duration(seconds: 3),
          onTimeout: () => LocationData.fromMap({}), // Return an empty LocationData instance
        );

    if (AppConstants.locationData?.latitude == null || AppConstants.locationData?.longitude == null) {
      AppConstants.locationData = await Location().getLocation();
    }

    final token = box.read(BoxKeys.token);
    log('Token: ${token ?? "No Token"}');

    final (permissionGranted, serviceEnabled) = await (
      Location().hasPermission(),
      Location().serviceEnabled(),
    ).wait;

    log('Permission: $permissionGranted, Service Enabled: $serviceEnabled');

    final route = (permissionGranted != PermissionStatus.granted || !serviceEnabled)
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
    if (!await Location().serviceEnabled()) {
      if (!await Location().requestService()) {
        return;
      }
    }

    var permissionGranted = await Location().hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await Location().requestPermission();
    }

    if (permissionGranted == PermissionStatus.granted) {
      final token = box.read(BoxKeys.token);
      final route = (token?.isEmpty ?? true) ? AppRoutes.getSignInRoute() : AppRoutes.getHome();
      Get.offAllNamed(route);
    }
  }

  void closeApp() {
    if (Platform.isAndroid) {
      SystemNavigator.pop(); // Close app on Android
    } else if (Platform.isIOS) {
      exit(0); // Close app on iOS
    }
  }
}
