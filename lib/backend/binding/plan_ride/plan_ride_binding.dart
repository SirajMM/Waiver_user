import 'package:get/get.dart';
import 'package:waiver_user/controller/plan_ride/plan_ride_controller.dart';

class PlanRideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PlanRideController(parser: Get.find()));
  }
}
