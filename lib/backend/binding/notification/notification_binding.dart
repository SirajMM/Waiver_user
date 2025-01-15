import 'package:get/get.dart';
import 'package:waiver_user/controller/notification/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NotificationController(parser: Get.find()));
  }
}
