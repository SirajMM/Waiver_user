import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/my_rides/my_rides_model.dart';
import 'package:waiver_user/backend/parser/my_rides/my_rides_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

class MyRidesController extends GetxController {
  final MyRidesParser parser;
  MyRidesController({required this.parser});

  RxList<Result> ridesData = <Result>[].obs;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    // try {
    //   isLoading.value = true;

    await getRides();
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent ==
          scrollController.position.pixels) {
        getRides(disableLoader: true);
      }
    });
    //   isError.value = false;
    // } catch (e) {
    //   isError.value = true;
    // } finally {
    //   isLoading.value = false;
    // }
  }

  ScrollController scrollController = ScrollController();

  int total = 0;
  int pageCount = 0;
  Future<void> getRides({bool disableLoader = false}) async {
    try {
      if (!disableLoader) {
        ridesData.clear();
        isLoading.value = true;
      }

      GetRidesResponseModel response = await ApiServices.getRides(
          queryParameter: {"count": pageCount.toString()});
      if (response.status == 200) {
        ridesData.addAll(response.data?.results ?? []);
        total = response.data?.count ?? 0;
        pageCount = pageCount + 1;
      } else {
        isError.value = true;
      }
    } catch (e) {
      isError.value = true;
    } finally {
      if (!disableLoader) isLoading.value = false;
    }
  }

  Future<void> addFavorite(String driverId, bool isFavDriver) async {
    try {
      if (isFavDriver) {
        AppConstants.showToast(message: 'Already a favourite driver');
        return;
      }
      isLoading.value = true;
      var response =
          await ApiServices.addFavoriteDriver(body: {"driver": driverId});
      if (response.status == 200) {
        AppConstants.showToast(message: 'Driver added as favourite');
        await getRides();
      }
    } catch (e) {
      AppConstants.showToast(message: 'Something went wrong');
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
