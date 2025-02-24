import 'package:get/get.dart';

import '../../backend/model/faq/faq_model.dart';

class FaqListingControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FaqListingController());
  }
}

class FaqListingController extends GetxController {
  @override
  void onInit() {
    super.onInit();

    faqList.value = Get.arguments;
  }

  RxList<Faq> faqList = <Faq>[].obs;
}
