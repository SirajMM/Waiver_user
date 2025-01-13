import 'package:get/get.dart';
import 'package:waiver_user/controller/setup_account/setup_account_controller.dart';

class SetupAccountBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SetupAccountController(parser: Get.find()));
  }
}
