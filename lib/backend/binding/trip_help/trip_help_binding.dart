import 'package:get/get.dart';
import 'package:waiver_user/controller/trip_help/trip_help_controller.dart';

class TripHelpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripHelpController(parser: Get.find()));
  }
}
