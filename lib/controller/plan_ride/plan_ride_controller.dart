import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
  late TextEditingController controllerPickUp;
  late TextEditingController controllerDestination;
  RxBool isLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
    args = Get.arguments as Map<String, dynamic>;
    isFromFav = args['fromFav'] ?? false;
    controllerPickUp = TextEditingController();
    controllerDestination = TextEditingController();
    pickupLocFocusNode = FocusNode();
    dropLocFocusNode = FocusNode();
    controllerDestination.text = homeController.destinationLocation.value?.name.value ?? '';
    controllerPickUp.text = homeController.pickUpLocation.value?.name.value ?? "";
    dropLocFocusNode.requestFocus();
    if (!homeController.choosingLcFromMap.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controllerDestination.clear();
        homeController.destinationLocation.value = null;
      });
    }
    pickupLocFocusNode.addListener(() {
      update();
    });
    dropLocFocusNode.addListener(() {
      update();
    });
    controllerPickUp.addListener(() {
      update();
    });
    controllerDestination.addListener(() {
      update();
    });
  }

  @override
  void dispose() {
    pickupLocFocusNode.dispose();
    dropLocFocusNode.dispose();
    controllerPickUp.dispose();
    controllerDestination.dispose();
    super.dispose();
  }

  RxList<Prediction> placesList = <Prediction>[].obs;
  bool isDestinationSelected = false;
  RxBool isSuggestionLoading = false.obs;

  Future<void> selectLocation({required Prediction location}) async {
    try {
      isLoading.value = true;
      // var selectedLocation = await locationFromAddress(location.description ?? "");
      var selectedLocation = await ApiServices.getLatAndLongFromAddress(queryParameters: {
        "address": location.description ?? "",
        "key": GoogleMapApiKeys.apiKey,
      });

      if (isDestinationSelected) {
        dropLocFocusNode.unfocus();
        // homeController.destinationLocation?.name.value = location.description ?? "";
        // homeController.destinationLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.destinationLocation?.longitude.value = selectedLocation.first.longitude;
        controllerDestination.text = location.description ?? "";
        homeController.destinationLocation.value = DropLocations(
          latitude: selectedLocation.results.first.geometry.location.lat,
          longitude: selectedLocation.results.first.geometry.location.lng,
          name: location.description ?? '',
        );
      } else {
        pickupLocFocusNode.unfocus();

        controllerPickUp.text = location.description ?? "";
        // homeController.pickUpLocation?.name.value = location.description ?? "";
        // homeController.pickUpLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.pickUpLocation?.longitude.value = selectedLocation.first.longitude;

        homeController.pickUpLocation.value = TripsLocations(
          latitude: selectedLocation.results.first.geometry.location.lat,
          longitude: selectedLocation.results.first.geometry.location.lng,
          name: location.description ?? '',
        );
      }
      placesList.clear();
    } catch (e) {
      AppConstants.showToast(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void confirmLocation() {
    if (homeController.destinationLocation.value != null) {
      homeController.choosingLcFromMap.value = false;
      Get.toNamed(AppRoutes.getRideOptions(), arguments: {'fromFav': isFromFav});
    } else {
      AppConstants.showToast(
          message: homeController.pickUpLocation.value == null
              ? 'Please select Pickup location'
              : 'Please select drop off location');
    }
  }

  Future<void> getSuggestion({required String location, bool isKeralaOnly = false}) async {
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
        queryParams.addAll({"location": "10.8505,76.2711", "radius": "200000", "strictbounds": "true"});
      }

      GetPredictionsResponseModel response =
          await ApiServices.getSuggestion(queryParameters: queryParams);
      if (isKeralaOnly) {
        placesList.value = response.predictions
                ?.where((p) => p.description?.contains(", Kerala") ?? false) // Filter Kerala cities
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

  Future<void> selectLocationFromMap() async {
    if (homeController.isFromFav.value) {
      Get.toNamed(AppRoutes.getHome());
    } else {
      Get.back();
    }
    homeController.choosingLcFromMap.value = true;

    final isPickupFocused = pickupLocFocusNode.hasFocus;
    homeController.isPickupLoc.value = isPickupFocused;

    final currentLat = homeController.currentLocation?.latitude ?? 0.0;
    final currentLng = homeController.currentLocation?.longitude ?? 0.0;
    final GoogleMapController mapController = await homeController.googleMapController.future;
    if (isPickupFocused) {
      homeController.pickUpLocation.value ??= TripsLocations(
        name: '',
        latitude: currentLat,
        longitude: currentLng,
      );

      final lat = homeController.pickUpLocation.value?.latitude.value ?? currentLat;
      final lng = homeController.pickUpLocation.value?.longitude.value ?? currentLng;

      mapController.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
    } else {
      final pickupLat = homeController.pickUpLocation.value?.latitude.value ?? currentLat;
      final pickupLng = homeController.pickUpLocation.value?.longitude.value ?? currentLng;
      final pickupName = homeController.pickUpLocation.value?.name.value ?? '';

      homeController.destinationLocation.value = DropLocations(
        name: pickupName,
        latitude: pickupLat,
        longitude: pickupLng,
      );

      final lat = homeController.destinationLocation.value?.latitude.value ?? pickupLat;
      final lng = homeController.destinationLocation.value?.longitude.value ?? pickupLng;

      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(lat, lng)),
      );
    }
  }
}
