import 'package:get/get.dart';
import 'package:waiver_user/controller/conectivity/conectivity_controller.dart';

class NetworkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NetworkController());
  }
}
