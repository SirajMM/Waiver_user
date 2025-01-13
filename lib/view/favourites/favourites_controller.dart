// import 'package:get/get.dart';
// import 'package:waiver_client/api_services/api_services.dart';
// import 'package:waiver_client/favourites/favourites_model.dart';
//
// import '../my_rides/my_rides_model.dart';
//
// class FavouritesControllerBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => FavouritesController());
//   }
// }
//
// class FavouritesController extends GetxController {
//   static FavouritesController get to => Get.find();
//
//   @override
//   void onInit() {
//     super.onInit();
//     getFavoriteDriver();
//   }
//
//   RxList<FavoriteDriverData> driverData = <FavoriteDriverData>[].obs;
//   RxBool isLoading = false.obs;
//   RxBool isError = false.obs;
//
//   getFavoriteDriver() async {
//     try {
//       isLoading.value = true;
//       GetFavoriteDriversResponseModel response =
//           await ApiServices.getFavoriteDrivers();
//       driverData.value = response.data ?? <FavoriteDriverData>[].obs;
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
//         getFavoriteDriver();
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
