import 'package:get/get.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';

class RideOptionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RideOptionsController(parser: Get.find()));
  }
}
