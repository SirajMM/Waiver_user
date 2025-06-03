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

import '../../backend/model/home/home_model.dart';

class PlanRideController extends GetxController {
  PlanRideParser parser;
  PlanRideController({required this.parser});
  late final Map<String, dynamic> args;
  late final bool isFromFav;
  final HomeController homeController = Get.find<HomeController>();
  late FocusNode pickupLocFocusNode;
  late FocusNode dropLocFocusNode;
  @override
  void onInit() {
    super.onInit();
    args = Get.arguments as Map<String, dynamic>;
    isFromFav = args['fromFav'] ?? false;
    pickupLocFocusNode = FocusNode();
    dropLocFocusNode = FocusNode();
    controllerDestination.text =
        homeController.destinationLocation?.name.value ?? '';
    controllerPickUp.text = homeController.pickUpLocation?.name.value ?? "";
    dropLocFocusNode.requestFocus();
    if (!homeController.choosingLcFromMap.value) {
      controllerDestination.clear();
      homeController.destinationLocation = null;
    }
  }

  @override
  void dispose() {
    pickupLocFocusNode.dispose();
    dropLocFocusNode.dispose();
    super.dispose();
  }

  TextEditingController controllerPickUp = TextEditingController();
  TextEditingController controllerDestination = TextEditingController();
  RxList<Prediction> placesList = <Prediction>[].obs;
  bool isDestinationSelected = false;
  RxBool isSuggestionLoading = false.obs;

  Future<void> selectLocation({required Prediction location}) async {
    try {
      var selectedLocation =
          await locationFromAddress(location.description ?? "");
      if (isDestinationSelected) {
        dropLocFocusNode.unfocus();
        // homeController.destinationLocation?.name.value = location.description ?? "";
        // homeController.destinationLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.destinationLocation?.longitude.value = selectedLocation.first.longitude;
        controllerDestination.text = location.description ?? "";
        homeController.destinationLocation = DropLocations(
          latitude: selectedLocation.first.latitude,
          longitude: selectedLocation.first.longitude,
          name: location.description ?? '',
        );
      } else {
        pickupLocFocusNode.unfocus();

        controllerPickUp.text = location.description ?? "";
        // homeController.pickUpLocation?.name.value = location.description ?? "";
        // homeController.pickUpLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.pickUpLocation?.longitude.value = selectedLocation.first.longitude;

        homeController.pickUpLocation = TripsLocations(
          latitude: selectedLocation.first.latitude,
          longitude: selectedLocation.first.longitude,
          name: location.description ?? '',
        );
      }
      placesList.clear();
    } catch (e) {
      AppConstants.showToast(message: e.toString());
    }
  }

  void confirmLocation() {
    if (homeController.pickUpLocation != null &&
        homeController.destinationLocation != null) {
      homeController.choosingLcFromMap.value = false;
      Get.toNamed(AppRoutes.getRideOptions(),
          arguments: {'fromFav': isFromFav});
    } else {
      AppConstants.showToast(
          message: homeController.pickUpLocation == null
              ? 'Please select Pickup location'
              : 'Please select drop off location');
    }
  }

  Future<void> getSuggestion(
      {required String location, bool isKeralaOnly = false}) async {
    try {
      if (location.isEmpty) {
        placesList.clear();
        return;
      }
      isSuggestionLoading.value = true;
      Map<String, String> queryParams = {
        "input": location,
        "key": GoogleMapApiKeys.apiKey,
        "components": "country:IND",
        "sessiontoken": DateTime.now().toIso8601String(),
      };

      if (isKeralaOnly) {
        queryParams.addAll({
          "location": "10.8505,76.2711",
          "radius": "200000",
          "strictbounds": "true"
        });
      }

      GetPredictionsResponseModel response =
          await ApiServices.getSuggestion(queryParameters: queryParams);
      if (isKeralaOnly) {
        placesList.value = response.predictions
                ?.where((p) =>
                    p.description?.contains(", Kerala") ??
                    false) // Filter Kerala cities
                .toList() ??
            [];
      } else {
        placesList.value = response.predictions ?? [];
      }
    } catch (e) {
      AppConstants.showToast(message: "OOPS,Something went wrong");
    } finally {
      isSuggestionLoading.value = false;
    }
  }

  void selectLocationFromMap() {
    Get.back();
    homeController.choosingLcFromMap.value = true;
    if (pickupLocFocusNode.hasFocus) {
      homeController.isPickupLoc.value = true;
    } else {
      homeController.isPickupLoc.value = false;
      if (homeController.destinationLocation == null) {
        homeController.destinationLocation = DropLocations(
          name: homeController.pickUpLocation?.name.value ?? '',
          longitude: homeController.pickUpLocation?.longitude.value ?? 0.0,
          latitude: homeController.pickUpLocation?.latitude.value ?? 0.0,
        );
      }
    }
  }
}
