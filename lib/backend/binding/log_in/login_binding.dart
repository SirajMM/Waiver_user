import 'package:get/get.dart';
import 'package:waiver_user/controller/log_in/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController(parser: Get.find()));
  }
}
