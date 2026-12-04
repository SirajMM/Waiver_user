import 'package:get/get.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController(parser: Get.find()), fenix: true);
    Get.lazyPut(() => HomeOffersController(), fenix: true);
  }
}
