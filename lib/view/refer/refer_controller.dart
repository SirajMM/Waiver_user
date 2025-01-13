import 'package:get/get.dart';

class ReferControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ReferController());
  }
}

class ReferController extends GetxController {
  static ReferController get to => Get.find();
}
