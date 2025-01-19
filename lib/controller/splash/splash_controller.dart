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

    String? token = box.read(BoxKeys.token);
    log('Token: ${token ?? "No Token"}');

    if ((token ?? "").isEmpty) {
      Get.offAllNamed(AppRoutes.getSignInRoute());
      return;
    }

    final permissionGranted = await location.hasPermission();
    final serviceEnabled = await location.serviceEnabled();
    log('Permission: $permissionGranted, Service Enabled: $serviceEnabled');

    if (permissionGranted != PermissionStatus.granted || !serviceEnabled) {
      Get.offNamed(AppRoutes.getLocation());
    } else {
      Get.offAllNamed(AppRoutes.getHome());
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
      Get.offAllNamed(AppRoutes.getHome());
    }
  }
}
