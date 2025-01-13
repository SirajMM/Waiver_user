import 'package:get/get.dart';
import 'package:waiver_user/controller/coupons/coupons_controller.dart';

class CouponsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CouponsController(parser: Get.find()));
  }
}
