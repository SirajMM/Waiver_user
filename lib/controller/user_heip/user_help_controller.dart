import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/user_heip/user_help_model.dart';
import 'package:waiver_user/backend/parser/user_heip/user_help_parser.dart';

class HelpController extends GetxController {
  final HelpParser parser;
  HelpController({required this.parser});
  @override
  void onInit() async {
    try {
      isLoading.value = true;
      await getHelpCategories();
      isError.value = false;
    } catch (error) {
      isError.value = true;
    } finally {
      isLoading.value = false;
    }
    super.onInit();
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  Future<void> getHelpCategories() async {
    GetHelpCategoriesResponseModel response =
        await ApiServices.getHelpCategories();
    helpCategories = response.data ?? [];
  }

  List<HelpCategory> helpCategories = <HelpCategory>[];
}
