import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/plan_ride/plan_ride_model.dart';
import 'package:waiver_user/backend/parser/plan_ride/plan_ride_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/google_map_api_keys.dart';
import 'package:waiver_user/core/constrains/service_area.dart';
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
    controllerDestination.text =
        homeController.destinationLocation.value?.name.value ?? '';
    controllerPickUp.text =
        homeController.pickUpLocation.value?.name.value ?? "";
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

  /// Places Autocomplete session token. One token covers every keystroke of a search plus
  /// the final selection, so Google bills it as one session. Reset after each selection.
  String? _sessionToken;

  /// Incremented per suggestion request so a slow, stale response can't overwrite a newer one.
  int _suggestionRequestId = 0;

  String _getSessionToken() => _sessionToken ??= _generateSessionToken();

  static String _generateSessionToken() {
    final random = Random.secure();
    return List.generate(32, (_) => random.nextInt(16).toRadixString(16))
        .join();
  }

  Future<void> selectLocation({required Prediction location}) async {
    var proceedToRideOptions = false;
    try {
      isLoading.value = true;
      // Geocode by place_id: exact match, unlike geocoding the description text.
      final placeId = location.placeId;
      var selectedLocation = await ApiServices.getLatAndLongFromAddress(
        queryParameters: placeId != null && placeId.isNotEmpty
            ? {"place_id": placeId, "key": GoogleMapApiKeys.apiKey}
            : {
                "address": location.description ?? "",
                "key": GoogleMapApiKeys.apiKey
              },
      );
      _sessionToken = null;

      final result = selectedLocation.results.firstOrNull;
      if (result == null) {
        AppConstants.showToast(
            message: 'Could not find this location, please try another');
        return;
      }

      if (!isDestinationSelected && !ServiceArea.isStateAllowed(result.state)) {
        AppConstants.showToast(
            message:
                'Pickup is available only in ${ServiceArea.allowedStatesLabel}');
        return;
      }

      if (isDestinationSelected) {
        dropLocFocusNode.unfocus();
        // homeController.destinationLocation?.name.value = location.description ?? "";
        // homeController.destinationLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.destinationLocation?.longitude.value = selectedLocation.first.longitude;
        controllerDestination.text = location.description ?? "";
        homeController.destinationLocation.value = DropLocations(
          latitude: result.geometry.location.lat,
          longitude: result.geometry.location.lng,
          name: location.description ?? '',
        );
        // Pickup already set: skip the extra "Confirm Location" tap.
        proceedToRideOptions = homeController.pickUpLocation.value != null;
      } else {
        pickupLocFocusNode.unfocus();

        controllerPickUp.text = location.description ?? "";
        // homeController.pickUpLocation?.name.value = location.description ?? "";
        // homeController.pickUpLocation?.latitude.value = selectedLocation.first.latitude;
        // homeController.pickUpLocation?.longitude.value = selectedLocation.first.longitude;

        homeController.pickUpLocation.value = TripsLocations(
          latitude: result.geometry.location.lat,
          longitude: result.geometry.location.lng,
          name: location.description ?? '',
        );
        // Already verified above; cache it so confirm doesn't geocode again.
        homeController.setPickupState(result.state,
            result.geometry.location.lat, result.geometry.location.lng);
      }
      placesList.clear();
    } catch (e) {
      AppConstants.showToast(message: e.toString());
    } finally {
      isLoading.value = false;
    }
    if (proceedToRideOptions) await confirmLocation();
  }

  Future<void> confirmLocation() async {
    if (isLoading.value) return; // ignore repeat taps while a check is running
    if (homeController.destinationLocation.value == null) {
      AppConstants.showToast(
          message: homeController.pickUpLocation.value == null
              ? 'Please select Pickup location'
              : 'Please select drop off location');
      return;
    }
    // Final gate for every pickup source (search, map pin, GPS default).
    isLoading.value = true;
    final pickupAllowed = await homeController.ensurePickupInServiceArea();
    isLoading.value = false;
    if (!pickupAllowed) return;

    homeController.choosingLcFromMap.value = false;
    Get.toNamed(AppRoutes.getRideOptions(), arguments: {'fromFav': isFromFav});
  }

  /// Fetches autocomplete suggestions. With [restrictToServiceArea], results are limited to
  /// [ServiceArea.allowedStates]; the exact state check runs in
  /// [selectLocation].
  Future<void> getSuggestion(
      {required String location, bool restrictToServiceArea = false}) async {
    final requestId = ++_suggestionRequestId;
    final query = location.trim();
    if (query.isEmpty) {
      placesList.clear();
      isSuggestionLoading.value = false;
      return;
    }
    try {
      isSuggestionLoading.value = true;
      final queryParams = <String, String>{
        "input": query,
        "key": GoogleMapApiKeys.apiKey,
        "components": "country:in",
        "sessiontoken": _getSessionToken(),
        if (restrictToServiceArea)
          "locationrestriction": ServiceArea.autocompleteRestriction,
      };

      final response =
          await ApiServices.getSuggestion(queryParameters: queryParams);
      if (requestId != _suggestionRequestId)
        return; // a newer search has started

      final predictions = response.predictions ?? [];
      placesList.value = restrictToServiceArea
          ? predictions
              .where((p) => ServiceArea.isPredictionAllowed(
                  p.terms?.map((t) => t.value ?? '').toList() ?? const []))
              .toList()
          : predictions;
    } catch (e) {
      if (requestId == _suggestionRequestId) {
        AppConstants.showToast(message: "OOPS,Something went wrong");
      }
    } finally {
      if (requestId == _suggestionRequestId) isSuggestionLoading.value = false;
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
    final GoogleMapController mapController =
        await homeController.googleMapController.future;
    if (isPickupFocused) {
      homeController.pickUpLocation.value ??= TripsLocations(
        name: '',
        latitude: currentLat,
        longitude: currentLng,
      );

      final lat =
          homeController.pickUpLocation.value?.latitude.value ?? currentLat;
      final lng =
          homeController.pickUpLocation.value?.longitude.value ?? currentLng;

      mapController.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
    } else {
      final pickupLat =
          homeController.pickUpLocation.value?.latitude.value ?? currentLat;
      final pickupLng =
          homeController.pickUpLocation.value?.longitude.value ?? currentLng;
      final pickupName = homeController.pickUpLocation.value?.name.value ?? '';

      homeController.destinationLocation.value = DropLocations(
        name: pickupName,
        latitude: pickupLat,
        longitude: pickupLng,
      );

      final lat =
          homeController.destinationLocation.value?.latitude.value ?? pickupLat;
      final lng = homeController.destinationLocation.value?.longitude.value ??
          pickupLng;

      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(lat, lng)),
      );
    }
  }
}
