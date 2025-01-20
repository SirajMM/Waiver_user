import 'package:get/get.dart';
import 'package:waiver_user/controller/conectivity/conectivity_controller.dart';
import 'package:waiver_user/controller/splash/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SplashController>(SplashController());
    Get.put<NetworkController>(NetworkController(), permanent: true);
  }
}
