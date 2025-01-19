import 'package:get/get.dart';
import 'package:waiver_user/controller/user_heip/user_help_controller.dart';

class UserHelBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HelpController(parser: Get.find()));
  }
}
