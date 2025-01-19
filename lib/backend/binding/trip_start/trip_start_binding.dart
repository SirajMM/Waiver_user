import 'package:get/get.dart';
import 'package:waiver_user/controller/trip_start/trip_start_controller.dart';

class TripStartControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripStartController(parser: Get.find()));
  }
}
