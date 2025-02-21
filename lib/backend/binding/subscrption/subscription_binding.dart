import 'package:get/get.dart';
import 'package:waiver_user/controller/subscrption/subscription_controller.dart';

class SubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SubscriptionController(parser: Get.find()));
  }
}
