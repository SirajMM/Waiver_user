import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/plan_ride/plan_ride_model.dart';
import 'package:waiver_user/backend/parser/plan_ride/plan_ride_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/google_map_api_keys.dart';
import 'package:waiver_user/helper/router.dart';

class PlanRideController extends GetxController {
  PlanRideParser parser;
  PlanRideController({required this.parser});
  final HomeController homeController = Get.find();
  @override
  void onInit() {
    super.onInit();

    controllerPickUp.text = homeController.pickUpLocation?.name.value ?? "";
  }

  TextEditingController controllerPickUp = TextEditingController();
  TextEditingController controllerDestination = TextEditingController();
  RxList<Prediction> placesList = <Prediction>[].obs;
  bool isDestinationSelected = false;

  selectLocation({required Prediction location}) async {
    var selectedLocation =
        await locationFromAddress(location.description ?? "");
    if (isDestinationSelected) {
      controllerDestination.text = location.description ?? "";
      homeController.destinationLocation?.name.value =
          location.description ?? "";
      homeController.destinationLocation?.latitude.value =
          selectedLocation.first.latitude;
      homeController.destinationLocation?.longitude.value =
          selectedLocation.first.longitude;
    } else {
      controllerPickUp.text = location.description ?? "";
      homeController.pickUpLocation?.name.value = location.description ?? "";
      homeController.pickUpLocation?.latitude.value =
          selectedLocation.first.latitude;
      homeController.pickUpLocation?.longitude.value =
          selectedLocation.first.longitude;
    }
    placesList.clear();
  }

  void confirmLocation() {
    if (homeController.pickUpLocation?.longitude != 0.0 &&
        homeController.destinationLocation?.longitude != 0.0) {
      Get.toNamed(AppRoutes.getRideOptions());
    } else {
      AppConstants.showToast(message: 'Please select drop off location');
    }
  }

  getSuggestion({required String location}) async {
    GetPredictionsResponseModel response =
        await ApiServices.getSuggestion(queryParameters: {
      "input": location,
      "key": GoogleMapApiKeys.apiKey,
      "sessiontoken": DateTime.now().toIso8601String()
    });
    placesList.value = response.predictions ?? [];
  }
}
