import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/favourite/favourites_model.dart';
import 'package:waiver_user/backend/model/my_rides/my_rides_model.dart';
import 'package:waiver_user/backend/parser/favourite/favourite_parser.dart';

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
      GetFavoriteDriversResponseModel response =
          await ApiServices.getFavoriteDrivers();
      driverData.value = response.data ?? <FavoriteDriverData>[].obs;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavorite(String driverId) async {
    try {
      isLoading.value = true;
      isError.value = false;

      AddFavoriteDriverResponseModel response =
          await ApiServices.removeFavoriteDriver(body: {"driver": driverId});
      ;
      if (response.status == 200) {
        getFavoriteDriver();
      } else {
        isError.value = true;
      }
    } catch (e) {
      isError.value = true;
    } finally {
      isLoading.value = false;
    }
  }
}
