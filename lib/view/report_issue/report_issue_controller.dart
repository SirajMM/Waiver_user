import 'package:get/get.dart';

class ReportIssueControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ReportIssueController());
  }
}

class ReportIssueController extends GetxController {
  static ReportIssueController get to => Get.find();
}
