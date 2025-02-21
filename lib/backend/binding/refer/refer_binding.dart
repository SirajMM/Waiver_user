import 'package:get/get.dart';
import 'package:waiver_user/controller/refer/refer_controller.dart';

class ReferBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ReferController(parser: Get.find()));
  }
}
