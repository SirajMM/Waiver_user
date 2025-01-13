// import 'package:flutter/cupertino.dart';
// import 'package:get/get.dart';
// import 'package:waiver_client/api_services/api_services.dart';
// import 'package:waiver_client/my_rides/my_rides_model.dart';
//
// class MyRidesControllerBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => MyRidesController());
//   }
// }
//
// class MyRidesController extends GetxController {
//   static MyRidesController get to => Get.find();
//
//   RxList<Result> ridesData = <Result>[].obs;
//   RxBool isLoading = false.obs;
//   RxBool isError = false.obs;
//
//   @override
//   Future<void> onInit() async {
//     super.onInit();
//     // try {
//     //   isLoading.value = true;
//
//     await getRides();
//     scrollController.addListener(() {
//       if (scrollController.position.maxScrollExtent ==
//           scrollController.position.pixels) {
//         getRides();
//       }
//     });
//     //   isError.value = false;
//     // } catch (e) {
//     //   isError.value = true;
//     // } finally {
//     //   isLoading.value = false;
//     // }
//   }
//
//   ScrollController scrollController = ScrollController();
//
//   int total = 0;
//   int pageCount = 0;
//   getRides() async {
//     GetRidesResponseModel response = await ApiServices.getRides(
//         queryParameter: {"count": pageCount.toString()});
//     if (response.status == 200) {
//       ridesData.addAll(response.data?.results ?? []);
//       total = response.data?.count ?? 0;
//       pageCount = pageCount + 1;
//     } else {
//       isError.value = true;
//     }
//   }
//
//   addFavorite(String driverId) async {
//     try {
//       isLoading.value = true;
//       isError.value = false;
//
//       AddFavoriteDriverResponseModel response =
//           await ApiServices.addFavoriteDriver(body: {"driver": driverId});
//       ;
//       if (response.status == 200) {
//       } else {
//         isError.value = true;
//       }
//     } catch (e) {
//       isError.value = true;
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   removeFavorite(String driverId) async {
//     try {
//       isLoading.value = true;
//       isError.value = false;
//
//       AddFavoriteDriverResponseModel response =
//           await ApiServices.removeFavoriteDriver(body: {"driver": driverId});
//       ;
//       if (response.status == 200) {
//       } else {
//         isError.value = true;
//       }
//     } catch (e) {
//       isError.value = true;
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }
