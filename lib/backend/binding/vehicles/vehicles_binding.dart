import 'package:get/get.dart';
import 'package:waiver_user/controller/vehicles/vehicles_controller.dart';

class VehiclesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => VehiclesController(parser: Get.find()));
  }
}
