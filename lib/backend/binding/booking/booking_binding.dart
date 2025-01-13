import 'package:get/get.dart';
import 'package:waiver_user/controller/booking/booking_controller.dart';

class BookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BookingController(parser: Get.find()));
  }
}
