import 'package:get/get.dart';
import 'package:waiver_user/controller/otp/otp_controller.dart';

class OtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OtpController(parser: Get.find()));
  }
}
