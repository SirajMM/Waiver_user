import 'package:get/get.dart';
import 'package:waiver_user/controller/side_menu/left_menu_controller.dart';

class SideMenuBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LeftMenuController(parser: Get.find()));
  }
}
