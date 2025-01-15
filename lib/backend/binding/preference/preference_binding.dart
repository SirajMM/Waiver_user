import 'package:get/get.dart';
import 'package:waiver_user/controller/preference/preferences_controller.dart';

class PreferencesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PreferencesController(parser: Get.find()));
  }
}
