import 'package:get/get.dart';
import 'package:waiver_user/controller/faq/faq_controller.dart';

class FaqBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FaqController(parser: Get.find()));
  }
}
