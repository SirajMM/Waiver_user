import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/faq/faq_model.dart';
import 'package:waiver_user/backend/parser/faq/faq_parser.dart';

class FaqController extends GetxController {
  final FaqParser parser;
  FaqController({required this.parser});
  @override
  void onInit() async {
    {
      try {
        isLoading.value = true;
        faqId = Get.arguments;
        await getFaqs();
        isError.value = false;
      } catch (error) {
        isError.value = true;
      } finally {
        isLoading.value = false;
      }
    }
    super.onInit();
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  getFaqs() async {
    FaqResponseModel response =
        await ApiServices.getFaqs(queryParameter: {"category": faqId});
    faqTopics = response.data ?? [];
  }

  String faqId = "";
  List<FaqModel> faqTopics = <FaqModel>[];
}
