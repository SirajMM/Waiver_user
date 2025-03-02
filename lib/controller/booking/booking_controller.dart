import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/trip_start/trip_start_model.dart';
import 'package:waiver_user/backend/parser/booking/booking_parser.dart';
import 'package:waiver_user/helper/router.dart';

import '../../backend/model/booking/booking_model.dart';
import '../../backend/model/home/home_model.dart';
import '../../backend/model/profile/profile_model.dart';
import '../../backend/model/ride_option/ride_options_model.dart';
import '../../backend/model/vehicles/vehicles_model.dart';

class BookingController extends GetxController implements GetxService {
  final BookingParser parser;
  BookingController({required this.parser});

  Rx<BookRideData> bookRideData = BookRideData().obs;
  RxDouble containerWidth = (0.0).obs;
  BookRideData argument = Get.arguments;
  String? pickupLocality;
  VehicleType? selectedVehicleType;
  int? selectedVehicleId;
  int? selectedTransmissionId;
  String? dropLocality;
  String? selectedDriverType = "";
  bool isSelected = false;
  TextEditingController controllerVehicleBrand = TextEditingController();
  TextEditingController controllerRegistrationNumber = TextEditingController();
  double? startLocLat;
  double? startLocLong;
  double? endLocLat;
  double? endLocLong;
  String? rideType;
  Transmission? selectedTransmissionType;
  List<Transmission> transmissionTypes = [];
  String? rideOptionDriverType;
  String driverType = "";
  String rideOptionId = "";
  RxList<RideOptionsData> rideOptionData = <RideOptionsData>[].obs;
  DateTime twoHoursLater = DateTime.now();
  DateTime twoDaysLater = DateTime.now();
  DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm:ss");
  String? bookingTime;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  String rideId = "";
  bool? isScheduled;
  RxString selectedValue = "".obs;
  List<VehicleType> vehicleTypes = [];
  RxList<VehicleData> vehicleData = <VehicleData>[].obs;
  String _rideOption = "car";
  String get rideOption => _rideOption;

  // void setCarOption(String option) {
  //   _rideOption = option;
  //   print(rideType);
  //   update();
  // }

  // get vehicles => _vehicles;
  // String _vehicles = "Cars";

  @override
  Future<void> onInit() async {
    super.onInit();
    try {
      isLoading.value = true;
      bookingTime = dateFormat.format(DateTime.now());
      isScheduled = false;
      startLocLat = double.tryParse(argument.startLocationLat ?? "0.0");
      startLocLong = double.tryParse(argument.startLocationLong ?? "0.0");
      endLocLat = double.tryParse(argument.endLocationLat ?? "0.0");
      endLocLong = double.tryParse(argument.endLocationLong ?? "0.0");
      rideType = argument.rideType;
      rideOptionDriverType = argument.driverType;

      dropLocality =
          (await getLocationDetails(endLocLat ?? 0.0, endLocLong ?? 0.0)) ?? "";
      print(startLocLat);
      print(startLocLong);
      print("=============================");
      getVehicles();
      getTransmissionTypes();
      await getRideOption();
      // rideOptionData = Get.arguments;
      twoHoursLater = twoHoursLater.add(Duration(hours: 2));
      twoDaysLater = twoDaysLater.add(Duration(days: 2));
      await getVehicleTypes();
    } finally {
      isLoading.value = false;
    }
    // Start the animation when the controller is initialized
  }

  //
  // List<BookingOptionsModel> bookingOptions = [
  //   BookingOptionsModel(
  //       rideIcon: AppIcons.chauffeurIcon,
  //       rideType: "Chauffeur (Driver)",
  //       rideTypeDescription: "Near by you",
  //       rideFare: "500",
  //       rideTime: "5 min",
  //       onTapColor: "white"),
  //   BookingOptionsModel(
  //       rideIcon: AppIcons.carIcon,
  //       rideType: "Prime Suv",
  //       rideTypeDescription: "Spacious SUVs",
  //       rideFare: "1000",
  //       rideTime: "10 min",
  //       onTapColor: "white"),
  //   BookingOptionsModel(
  //       rideIcon: AppIcons.minivanIcon,
  //       rideType: "Taxi 4 Seat",
  //       rideTypeDescription: "Spacious SUVs",
  //       rideFare: "800",
  //       rideTime: "30 min",
  //       onTapColor: "white"),
  //   BookingOptionsModel(
  //       rideIcon: AppIcons.minivanIcon,
  //       rideType: "Prime Suv",
  //       rideTypeDescription: "Spacious SUVs",
  //       rideFare: "750",
  //       rideTime: "10 min",
  //       onTapColor: "white"),
  // ];
  // Selected index
  RxInt selectedIndex = (-1).obs;

  Future<void> getVehicleTypes() async {
    GetVehicleTypeResponseModel response = await ApiServices.getVehicleTypes();
    vehicleTypes = response.data ?? [];
  }

  // Method to update selected index
  void updateSelectedIndex(int index) {
    selectedIndex.value = index;
  }

  void startAnimation() {
    // Set the new width of the container
    containerWidth = (150.0).obs; // Change this value to adjust the final width
  }

  Future<void> getRideOption() async {
    isLoading.value = true;
    RideOptionsResponse response = await ApiServices.getRideOptions(body: {
      "start_loc_long": startLocLong.toString(),
      "start_loc_lat": startLocLat.toString(),
      "end_loc_long": endLocLong.toString(),
      "end_loc_lat": endLocLat.toString(),
      "ride_type": rideType,
      "driver_type": rideOptionDriverType,
    });
    if (response.status == 200) {
      rideOptionData.value = response.data ?? [];
    }
  }

  Future<String?> getLocationDetails(double latitude, double longitude) async {
    GoogleLocationResponse response =
        await ApiServices.getCurrentLocation(latitude, longitude);

    for (var result in response.results ?? []) {
      for (var addressComponent in result.addressComponents ?? []) {
        if ((addressComponent.types?.contains("sublocality") ?? false) ||
            (addressComponent.types?.contains("subpremise") ?? false)) {
          return addressComponent.shortName;
        }
      }
    }

    return null; // Return null if no sublocality or subpremise is found
  }

  // Future<void> rideConfirm() async {
  //   print(pickupLocality);
  //   print(dropLocality);
  //   print("dropLocality================");
  //   try {
  //     isLoading.value = true;
  //
  //     BookRideResponse response = await ApiServices.bookRide(body: {
  //       "start_loc_long": startLocLong?.toStringAsFixed(6),
  //       "start_loc_lat": startLocLat?.toStringAsFixed(6),
  //       "end_loc_long": endLocLong?.toStringAsFixed(6),
  //       "end_loc_lat": endLocLat?.toStringAsFixed(6),
  //       "ride_type": rideType,
  //       "start_loc": pickupLocality,
  //       "end_loc": dropLocality,
  //       "booking_time": bookingTime,
  //       "ride_option_id": rideOptionId,
  //       "driver_type": driverType,
  //       "vehicle_id": selectedValue.value,
  //       "schedule": isScheduled ?? false ? 1 : 0,
  //     });
  //
  //     if (response.status == 200) {
  //       bookRideData.value = response.data ?? BookRideData();
  //       rideId = response.data?.id ?? "";
  //       if (isScheduled ?? false) {
  //         Future.delayed(Duration(seconds: 5), () {
  //           Get.toNamed(AppRoutes.getHome());
  //         });
  //       }
  //     }
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  startTrip({required OrderDetailsModel data}) {
    startAnimation();
    Future.delayed(Duration(seconds: 2), () {
      Get.toNamed(AppRoutes.getTripStart(), arguments: [
        startLocLong,
        startLocLat,
        endLocLong,
        endLocLat,
        rideId,
        data,
      ]);
    });
  }

  Future<void> getVehicles() async {
    try {
      isLoading.value = true;
      GetVehicles response = await ApiServices.getVehicles();
      if (response.status == 200) {
        vehicleData.value = response.data ?? [];
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTransmissionTypes() async {
    GetTransmissionTypeResponseModel response =
        await ApiServices.getTransmissionTypes();
    transmissionTypes = response.data ?? [];
  }
}
