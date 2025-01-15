import 'package:get/get.dart';
import 'package:waiver_user/controller/settings/settings_controller.dart';

class SettingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SettingController(parser: Get.find()));
  }
}
