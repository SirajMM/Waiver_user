import 'package:get/get.dart';
import 'package:waiver_user/controller/ride_start/ride_start_controller.dart';

class RideStartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RideStartController(parser: Get.find()));
  }
}
