import 'dart:async';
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
import '../../view/home/widgets/order_confirm_popup.dart';

class RideOptionsController extends GetxController implements GetxService {
  final RideOptionsParser parser;
  RideOptionsController({required this.parser});

  Future<void> onInit() async {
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
      final HomeController homeController = Get.find();
      log('ride option ${homeController.selectedRideOption.value}');
      if (homeController.selectedRideOption.value != null) {
        isContinueButtonLoading.value = true;

        // Map<String, dynamic> body = {
        //   "start_loc_long": homeController.pickUpLocation?.longitude.value
        //       ?.toStringAsFixed(6),
        //   "start_loc_lat":
        //       homeController.pickUpLocation?.latitude.value?.toStringAsFixed(6),
        //   "end_loc_long": homeController.destinationLocation?.longitude.value
        //       ?.toStringAsFixed(6),
        //   "end_loc_lat": homeController.destinationLocation?.latitude.value
        //       ?.toStringAsFixed(6),
        //   "ride_type": selectedTripMode.value?.code,
        //   "start_loc": homeController.pickUpLocation?.name.value,
        //   "end_loc": homeController.destinationLocation?.name.value,
        //   "booking_time": isSchedule
        //       ? bookingTime?.changeDateFormat(format: "yyyy-MM-dd HH:mm:ss")
        //       : DateTime.now().toIso8601String(),
        //   "ride_option_id": homeController.selectedRideOption.value?.id,
        //   "driver_type": homeController.selectedTripTypes.value?.typeCode,
        //   "vehicle_id": selectedVehicle.value?.id,
        //   "schedule": isSchedule ? 1 : 0,
        //   "payment_type": paymentType
        // };

        Map<String, dynamic> body = {
          "ride_type": selectedTripMode.value?.code,
          "start_loc": homeController.pickUpLocation?.name.value,
          "end_loc": homeController.destinationLocation?.name.value,
          "start_loc_long": homeController.pickUpLocation?.longitude.value
              ?.toStringAsFixed(6),
          "start_loc_lat":
              homeController.pickUpLocation?.latitude.value?.toStringAsFixed(6),
          "end_loc_long": homeController.destinationLocation?.longitude.value
              ?.toStringAsFixed(6),
          "end_loc_lat": homeController.destinationLocation?.latitude.value
              ?.toStringAsFixed(6),
          "booking_time": isSchedule
              ? bookingTime?.changeDateFormat(format: "yyyy-MM-dd HH:mm:ss")
              : DateTime.now().toIso8601String(),
          "driver_type": homeController.selectedTripTypes.value?.typeCode,
          "ride_option_id": homeController.selectedRideOption.value?.id,
          "schedule": isSchedule,
          "vehicle_id": selectedVehicle.value?.id,
          "payment_type": paymentType
        };

        if (homeController.selectedTripTypes.value?.typeCode ==
            DriverTypes.chauffeur) {
          if (selectedVehicle.value == null) {
            AppConstants.showToast(message: 'Please Select one vehicle');
          } else {
            BookRideResponse response = await ApiServices.bookRide(body: body);
            box.write(BoxKeys.rideId, response.data?.id);
            box.write(BoxKeys.driverId, response.data?.driver);
            if (response.status == 200 || response.status == 201) {
              // PaymentSuccessModel paymentSetResponse =
              //     await ApiServices.setPaymentType(body: {
              //   "ride_id": response.data?.id,
              //   "payment_type": paymentType
              // });

              Get.until((route) => route.settings.name == AppRoutes.home);
              if (!isSchedule) {
                Get.bottomSheet(
                  OrderConfirmPopUp(tripType: 'CHR'),
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  isDismissible: false,
                  enableDrag: false,
                );
              } else {
                Get.bottomSheet(
                  OrderConfirmPopUp(tripType: 'CHR'),
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  isDismissible: false,
                  enableDrag: false,
                );
              }
              clearSelectedFields();
            }
          }
        } else {
          BookRideResponse response = await ApiServices.bookRide(body: body);
          box.write(BoxKeys.rideId, response.data?.id);
          box.write(BoxKeys.driverId, response.data?.driver);
          if (response.status == 200) {
            // PaymentSuccessModel paymentSetResponse =
            //     await ApiServices.setPaymentType(body: {
            //   "ride_id": response.data?.id,
            //   "payment_type": paymentType
            // });

            Get.until((route) => route.settings.name == AppRoutes.getHome());
            if (!isSchedule) {
              Get.bottomSheet(
                OrderConfirmPopUp(tripType: 'DVR'),
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                isDismissible: false,
                enableDrag: false,
              );
            } else {
              AppConstants.showToast(message: "Trip has been scheduled");
            }
            clearSelectedFields();
          }
        }
      } else {
        AppConstants.showToast(message: "Select ride option to continue");
      }
    } catch (error, stackTrace) {
      log('$error', error: error, stackTrace: stackTrace);
      AppConstants.showToast(message: "Oops Something went wrong");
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
