import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/backend/model/ride_option/ride_options_model.dart';
import 'package:waiver_user/backend/model/trip_start/trip_start_model.dart';
import 'package:waiver_user/backend/model/vehicles/vehicles_model.dart';
import 'package:waiver_user/backend/parser/ride_option/ride_options_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';
import 'package:waiver_user/view/ride_options/ride_options_view.dart';

import '../../backend/model/booking/booking_model.dart';
import '../../backend/model/home/home_model.dart';
import '../../core/widgets/sheduled_dialog.dart';
import '../../view/home/home_view.dart';
import '../../view/home/widgets/order_confirm_popup.dart';

class RideOptionsController extends GetxController implements GetxService {
  final RideOptionsParser parser;
  RideOptionsController({required this.parser});

  @override
  void onInit() async {
    super.onInit();
    try {
      isLoading.value = true;
      await Future.wait([
        getVehicles(),
        getVehicleTypes(),
        getTransmissionTypes(),
      ]);
    } catch (error) {
      isError.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  RxList<RideOptionsData>? rideOptionData = <RideOptionsData>[].obs;
  String? paymentType;
  RxString tripType = ''.obs;
  Rx<PaymentMethodData?> selectedPaymentMethod = Rx<PaymentMethodData?>(null);
  List<PaymentMethodData> paymentOption = [
    PaymentMethodData(
        name: "Cash", image: "currency_rupee", subtext: "Pay with cash"),
    PaymentMethodData(
        name: "Online", image: "credit_card", subtext: "Visa, MasterCard"),
  ];

  Rx<TripsModeModel?> selectedTripMode = Rx<TripsModeModel?>(null);
  List<TripsModeModel> tripModes = [
    TripsModeModel(
        text: "One Way Trip",
        subText: "Single Journey; Drop-off",
        code: TripMode.oneWayTrip),
    TripsModeModel(
        text: "Round Trip",
        subText: "Return Journey in Same Vehicle",
        code: TripMode.roundTrip),
  ];

  List<TripTypeModel> tripTypes = [
    TripTypeModel(
        text: "Chauffeur",
        code: DriverTypes.chauffeur,
        image: AppIcons.chauffeurIcon),
    TripTypeModel(
        text: "Cab", code: DriverTypes.driver, image: AppIcons.cabIcon),
  ];

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  RxBool isRideOptionsLoading = false.obs;
  RxBool isVehicleLoading = false.obs;
  RxList<VehicleData> vehicles = <VehicleData>[].obs;
  List<VehicleType> vehicleTypes = [];
  List<Transmission> transmissionTypes = [];

  Future<void> getVehicles() async {
    try {
      isVehicleLoading.value = true;
      selectedVehicle.value = null;
      GetVehicles response = await ApiServices.getVehicles();
      if (response.status == 200) {
        vehicles.value = response.data ?? [];
      }
    } catch (e) {
      AppConstants.showToast(message: 'Oops something went wrong');
    } finally {
      isVehicleLoading.value = false;
    }
  }

  Future<void> getVehicleTypes() async {
    GetVehicleTypeResponseModel response = await ApiServices.getVehicleTypes();
    vehicleTypes = response.data ?? [];
  }

  TextEditingController controllerVehicleBrand = TextEditingController();
  TextEditingController controllerRegistrationNumber = TextEditingController();
  Rx<VehicleData?> selectedVehicle = Rx<VehicleData?>(null);
  Transmission? selectedTransmission;
  VehicleType? selectedVehicleType;

  RxBool isAddVehicleLoading = false.obs;

  Future<void> addVehicle() async {
    if (addNewVehicleFormKey.currentState?.validate() ?? false) {
      try {
        isAddVehicleLoading.value = true;
        AddvehicleResponseModel response = await ApiServices.addVehicle(body: {
          "name": controllerVehicleBrand.text,
          "registration_number": controllerRegistrationNumber.text,
          "vehicle_type": selectedVehicleType?.id,
          "transmission_type": selectedTransmission?.id,
        });
        if (response.status == 200) {
          controllerRegistrationNumber.clear();
          controllerVehicleBrand.clear();
          selectedVehicleType = null;
          selectedTransmission = null;
          VehicleData newVehicle = VehicleData(
              id: response.data?.id,
              name: response.data?.name,
              registrationNumber: response.data?.registrationNumber,
              createdAt: response.data?.createdAt,
              updatedAt: response.data?.updatedAt,
              user: "",
              vehicleType: response.data?.vehicleType,
              isDeleteButtonLoading: RxBool(false));
          selectedVehicle.value = newVehicle;
          vehicles.add(newVehicle);
          Get.back();
        }
      } finally {
        isAddVehicleLoading.value = false;
      }
    }
  }

  Future<void> getTransmissionTypes() async {
    GetTransmissionTypeResponseModel response =
        await ApiServices.getTransmissionTypes();
    transmissionTypes = response.data ?? [];
  }

  bool isSchedule = false;
  DateTime? bookingTime;

  RxBool isContinueButtonLoading = false.obs;

  Future<void> bookRide() async {
    try {
      final HomeController homeController = Get.find<HomeController>();

      final selectedRideOption = homeController.selectedRideOption.value;
      final selectedTripType = homeController.selectedTripTypes.value;
      final pickUp = homeController.pickUpLocation;
      final destination = homeController.destinationLocation;
      final bool isFromFav = homeController.isFromFav.value;
      if (selectedRideOption == null && !homeController.isFromFav.value) {
        AppConstants.showToast(message: "Select ride option to continue");
        return;
      }

      isContinueButtonLoading.value = true;

      final Map<String, dynamic> body = {
        "ride_type": selectedTripMode.value?.code,
        "start_loc": pickUp?.name.value,
        "end_loc": destination?.name.value,
        "start_loc_long": pickUp?.longitude.value?.toStringAsFixed(6),
        "start_loc_lat": pickUp?.latitude.value?.toStringAsFixed(6),
        "end_loc_long": destination?.longitude.value?.toStringAsFixed(6),
        "end_loc_lat": destination?.latitude.value?.toStringAsFixed(6),
        "booking_time": (isSchedule
            ? bookingTime?.changeDateFormat(format: "yyyy-MM-dd HH:mm:ss")
            : DateTime.now().toIso8601String()),
        "driver_type": isFromFav
            ? homeController.driverType.value
            : selectedTripType?.typeCode,
        "ride_option_id": selectedRideOption?.id ?? '',
        "schedule": isSchedule,
        "vehicle_id": selectedVehicle.value?.id,
        "payment_type": paymentType,
        if (isFromFav) "driver_id": homeController.driverId.value,
      };

      if (selectedTripType?.typeCode == DriverTypes.chauffeur &&
          selectedVehicle.value == null) {
        AppConstants.showToast(message: 'Please select a vehicle');
        return;
      }

      final response = isFromFav
          ? await ApiServices.bookFavRide(body: body)
          : await ApiServices.bookRide(body: body);

      if (response.status == 200 || response.status == 201) {
        box.write(BoxKeys.rideId, response.data?.id);
        box.write(BoxKeys.driverId, response.data?.driver);

        Get.until((route) => route.settings.name == AppRoutes.getHome());
        Get.back();
        if (selectedTripType?.typeCode == DriverTypes.chauffeur &&
            !isSchedule) {
          Get.bottomSheet(
            OrderConfirmPopUp(tripType: 'CHR'),
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            isDismissible: false,
            enableDrag: false,
          );
        } else if (!isSchedule) {
          Get.bottomSheet(
            OrderConfirmPopUp(tripType: 'DVR'),
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            isDismissible: false,
            enableDrag: false,
          );
        } else {
          Get.dialog(RideScheduledDialog());
          AppConstants.showToast(message: "Trip has been scheduled");
        }

        clearSelectedFields();
      } else {
        AppConstants.showToast(message: "Failed to book ride");
      }
    } catch (error, stackTrace) {
      // log('Error while booking ride: $error',
      //     error: error, stackTrace: stackTrace);
      // AppConstants.showToast(message: "Oops, something went wrong");
      AppConstants.handleError(error, s: stackTrace);
    } finally {
      await Future.delayed(Duration(milliseconds: 200));
      isContinueButtonLoading.value = false;
    }
  }

  Future<void> getRideOptions() async {
    if (selectedTripMode.value != null) {
      try {
        final HomeController homeController = Get.find();

        homeController.rideOptions.clear();
        isRideOptionsLoading.value = true;
        RideOptionsResponse response = await ApiServices.getRideOptions(body: {
          "start_loc_long": homeController.pickUpLocation?.longitude.value
              ?.toStringAsFixed(6),
          "start_loc_lat":
              homeController.pickUpLocation?.latitude.value?.toStringAsFixed(6),
          "end_loc_long": homeController.destinationLocation?.longitude.value
              ?.toStringAsFixed(6),
          "end_loc_lat": homeController.destinationLocation?.latitude.value
              ?.toStringAsFixed(6),
          "ride_type": selectedTripMode.value?.code,
          "driver_type": tripType.value,
          // "driver_type": homeController.selectedTripTypes.value?.typeCode,
        });
        if (response.data != null && (response.data?.isNotEmpty ?? false)) {
          homeController.rideOptions.assignAll(response.data!.toList());
        }

        log(homeController.rideOptions.toString());
        await Future.delayed(Duration(milliseconds: 1000));
        Get.bottomSheet(ConfirmBookingBottomSheet(tripType: tripType.value),
            isScrollControlled: true);
      } on HttpException catch (e) {
        log(e.toString());
        AppConstants.showToast(message: e.message);
      } catch (e) {
        AppConstants.showToast(message: e.toString());
      } finally {
        isRideOptionsLoading.value = false;
      }
    } else {
      AppConstants.showToast(message: "Please any one ride option");
    }
  }

  TripType chauffeur = TripType(
      text: "chauffeur",
      image: AppIcons.chauffeurIcon,
      typeCode: DriverTypes.chauffeur);
  GlobalKey<FormState> addNewVehicleFormKey = GlobalKey();

  TripType driver = TripType(
      text: "CAB", image: AppIcons.cabIcon, typeCode: DriverTypes.driver);

  void paymentSelection(PaymentMethodData paymentOption) {
    final homeController = Get.find<HomeController>();

    paymentType = paymentOption.name == "Cash" ? "CSH" : "ONL";
    selectedPaymentMethod.value = paymentOption;

    if (homeController.isFromFav.value) {
      tripType.value = homeController.driverType.value;

      if (tripType.value == DriverTypes.chauffeur) {
        getVehicles();
        showModalBottomSheet(
          context: Get.context!,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => SelectVehicleBottomSheett(),
        );
      } else {
        bookRide();
      }
    } else {
      tripType.value = '';
      Get.back();
      Get.bottomSheet(TripTypeBottomSheet());
    }
  }

  void clearSelectedFields() {
    final HomeController homeController = Get.find();

    homeController.selectedTripTypes.value = null;
    homeController.selectedRideOption.value = null;
    selectedVehicle.value = null;
    selectedPaymentMethod.value = null;
    selectedTripMode.value = null;
    paymentType = null;
  }
}
