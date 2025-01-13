import 'package:get/get.dart';

class TripDetailsControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TripDetailsController());
  }
}

class TripDetailsController extends GetxController {
  static TripDetailsController get to => Get.find();
}
