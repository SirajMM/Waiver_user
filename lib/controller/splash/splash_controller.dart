import 'dart:developer';

import 'package:get/get.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class SplashController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
    await Future.delayed(Duration(seconds: 3), () {
      String? token = box.read(BoxKeys.token);
      log(box.read(BoxKeys.token).toString());
      (token ?? "").isEmpty
          ? Get.offAllNamed(AppRoutes.getSignInRoute())
          : Get.offAllNamed(AppRoutes.getHome());
    });
  }
}
