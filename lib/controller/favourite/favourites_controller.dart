import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/favourite/favourites_model.dart';
import 'package:waiver_user/backend/model/my_rides/my_rides_model.dart';
import 'package:waiver_user/backend/parser/favourite/favourite_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

import '../../core/constrains/get_storage_constants.dart';
import '../../helper/router.dart';
import '../home/home_controller.dart';

class FavouritesController extends GetxController {
  final FavouritesParser parser;
  FavouritesController({required this.parser});

  @override
  void onInit() {
    super.onInit();
    getFavoriteDriver();
  }

  RxList<FavoriteDriverData> driverData = <FavoriteDriverData>[].obs;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;

  Future<void> getFavoriteDriver() async {
    try {
      isLoading.value = true;
      GetFavoriteDriversResponseModel response = await ApiServices.getFavoriteDrivers();
      driverData.value = response.data ?? <FavoriteDriverData>[].obs;
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavorite(FavoriteDriverData item) async {
    try {
      // isLoading.value = true;
      isError.value = false;
      item.isDeleteButtonLoading!.value = true;
      AddFavoriteDriverResponseModel response =
          await ApiServices.removeFavoriteDriver(body: {"driver": item.driver ?? ''});

      if (response.status == 200) {
        driverData.remove(item);
        AppConstants.showToast(message: '${item.driverName} removed from favourites');
      } else {
        isError.value = true;
      }
    } catch (e) {
      isError.value = true;
      AppConstants.showToast(message: 'Oops something went wrong');
    } finally {
      item.isDeleteButtonLoading!.value = false;
    }
  }

  void bookFromFav(FavoriteDriverData item) {
    final HomeController homeController = Get.find<HomeController>();
    if (homeController.passengerState.value == PassengerState.idle) {
      homeController.isFromFav.value = true;
      homeController.driverId.value = item.driver ?? "";
      homeController.driverType.value = item.driverType ?? '';

      Get.toNamed(
        AppRoutes.getSelectLocations(),
        arguments: {'fromFav': true},
      );
    } else {
      AppConstants.showToast(message: 'Complete ongoing ride first.');
    }
  }
}
