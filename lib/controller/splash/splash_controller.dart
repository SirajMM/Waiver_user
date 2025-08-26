import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart' as p_handler;
import 'package:waiver_user/core/constrains/app_constants.dart';

import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class SplashController extends GetxController implements GetxService {
  @override
  void onInit() async {
    super.onInit();
    // await Future.delayed(Duration(milliseconds: 500));
    Location location = Location();

    if (!await location.serviceEnabled()) {
      if (!await location.requestService()) {
        log("Location services are disabled.");
        closeApp();
        return;
      }
    }

    // AppConstants.locationData = await g_loc.Geolocator.getLastKnownPosition();
    // AppConstants.locationData = await location.getLocation().timeout(
    //       Duration(seconds: 3),
    //       onTimeout: () =>
    //           LocationData.fromMap({}), // Return an empty LocationData instance

    //     );

    await Future.delayed(Duration(milliseconds: 800));

    // if (AppConstants.locationData?.latitude == null ||
    //     AppConstants.locationData?.longitude == null) {
    //   final locationSettings =
    //       g_loc.LocationSettings(accuracy: g_loc.LocationAccuracy.lowest);
    //   AppConstants.locationData = await g_loc.Geolocator.getCurrentPosition(
    //       locationSettings: locationSettings);
    // }

    AppConstants.locationData = getLocationData();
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
    if (permissionGranted == PermissionStatus.deniedForever) {
      bool opened = await p_handler.openAppSettings();
      if (!opened) {
        log("Could not open app settings.");
      }
    }

    if (permissionGranted == PermissionStatus.granted) {
      final token = box.read(BoxKeys.token);
      final route = (token?.isEmpty ?? true) ? AppRoutes.getSignInRoute() : AppRoutes.getHome();
      Get.offAllNamed(route);
    }
  }

  Future<void> goToRoute() async {
    PermissionStatus permissionGranted = await Location().hasPermission();
    if (permissionGranted == PermissionStatus.granted) {
      final token = box.read(BoxKeys.token);
      final route = (token?.isEmpty ?? true) ? AppRoutes.getSignInRoute() : AppRoutes.getHome();
      Get.offAllNamed(route);
    }
  }

  void closeApp() {
    if (Platform.isAndroid) {
      SystemNavigator.pop();
    } else if (Platform.isIOS) {
      exit(0);
    }
  }

  LocationData? getLocationData() {
    final data = box.read(BoxKeys.lastLocation);
    if (data != null) {
      return LocationData.fromMap({
        'latitude': data['latitude'],
        'longitude': data['longitude'],
        'accuracy': data['accuracy'],
        'altitude': data['altitude'],
        'speed': data['speed'],
        'speedAccuracy': data['speedAccuracy'],
        'heading': data['heading'],
        'time': data['time'],
      });
    }
    return null;
  }
}
