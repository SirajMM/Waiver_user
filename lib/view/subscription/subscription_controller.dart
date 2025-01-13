// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:waiver_client/api_services/api_services.dart';
// import 'package:waiver_client/subscription/subscription_model.dart';
//
// class SubscriptionControllerBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => SubscriptionController());
//   }
// }
//
// class SubscriptionController extends GetxController {
//   static SubscriptionController get to => Get.find();
//
//   @override
//   void onInit() {
//     super.onInit();
//     getSubscriptionTypes();
//   }
//
//   RxList<SubscriptionTypeData> subData = <SubscriptionTypeData>[].obs;
//   RxBool isLoading = false.obs;
//   RxBool isError = false.obs;
//
//   getSubscriptionTypes() async {
//     SubscriptionTypes response = await ApiServices.getSubscriptionsTypes();
//     subData.value = response.data ?? <SubscriptionTypeData>[].obs;
//   }
// }
