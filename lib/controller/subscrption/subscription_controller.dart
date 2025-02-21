import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/subscrption/subscription_model.dart';
import 'package:waiver_user/backend/parser/subscrption/subscription_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

class SubscriptionController extends GetxController {
  final SubscriptionParser parser;
  SubscriptionController({required this.parser});
  @override
  void onInit() {
    super.onInit();
    getSubscriptionTypes();
  }

  RxList<SubscriptionTypeData> subData = <SubscriptionTypeData>[].obs;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  RxBool isListCompeted = false.obs;

  Future<void> getSubscriptionTypes() async {
    try {
      isLoading.value = true;
      SubscriptionTypes response = await ApiServices.getSubscriptionsTypes();
      if (response.status == 200) {
        subData.value = response.data ?? <SubscriptionTypeData>[].obs;
      } else {
        isError.value = true;
        AppConstants.showToast(
            message: response.message ?? 'OOPS,Something went wrong');
      }
    } catch (e) {
      isError.value = true;
      AppConstants.showToast(message: 'OOPS,Something went wrong');
    } finally {
      isLoading.value = false;
    }
  }
}
