import 'package:get/get.dart';
import 'package:waiver_user/controller/my_rides/my_rides_controller.dart';

class MyRidesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MyRidesController(parser: Get.find()));
  }
}
