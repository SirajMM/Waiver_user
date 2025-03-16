import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/backend/model/vehicles/vehicles_model.dart';
import 'package:waiver_user/backend/parser/vehicles/vehicles_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

import '../../backend/model/booking/booking_model.dart';

class VehiclesController extends GetxController {
  final VehiclesParser parser;
  VehiclesController({required this.parser});
  RxList<VehicleData> vehicleData = <VehicleData>[].obs;
  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  VehicleType? selectedVehicleType;
  int? selectedVehicleId;
  int? selectedTransmissionId;
  List<VehicleType> vehicleTypes = [];
  Transmission? selectedTransmissionType;
  List<Transmission> transmissionTypes = [];
  TextEditingController controllerVehicleBrand = TextEditingController();
  TextEditingController controllerRegistrationNumber = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();

    try {
      isLoading.value = true;
      await Future.wait([
        getVehicles(),
        getVehicleTypes(),
        getTransmissionTypes(), // Added missing parenthesis and comma
      ]);
      isError.value = false;
    } catch (error) {
      isError.value = true; // This should be true, not false
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getVehicles() async {
    try {
      isLoading.value = true;
      GetVehicles response = await ApiServices.getVehicles();
      if (response.status == 200) {
        vehicleData.value = response.data ?? [];
      } else {
        isError.value = true;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getVehicleTypes() async {
    GetVehicleTypeResponseModel response = await ApiServices.getVehicleTypes();
    vehicleTypes = response.data ?? [];
  }

  Future<void> addVehicle() async {
    try {
      isLoading.value = true;
      if (vehicleData.any((e) =>
          e.registrationNumber!.toLowerCase() ==
          controllerRegistrationNumber.text.toLowerCase())) {
        AppConstants.showToast(message: 'Vehicle already added');
        return;
      }
      AddvehicleResponseModel response = await ApiServices.addVehicle(body: {
        "name": controllerVehicleBrand.text,
        "registration_number": controllerRegistrationNumber.text,
        "vehicle_type": selectedVehicleId.toString(),
        "transmission_type": selectedTransmissionId.toString()
      });
      if (response.status == 200) {
        selectedVehicleType = null;
        selectedVehicleId = null;
        selectedTransmissionType = null;
        selectedTransmissionId = null;
        controllerRegistrationNumber.clear();
        controllerVehicleBrand.clear();
        getVehicles();
        Get.back();
        AppConstants.showToast(
            message: 'Vehicle added successfully', isSuccess: true);
      }
    } catch (e) {
      AppConstants.showToast(message: 'OOPs Something went wrong');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeVehicle(VehicleData item) async {
    try {
      item.isDeleteButtonLoading.value = true;
      final resp =
          await ApiServices.removeVehicle(body: {"vehicle_id": item.id ?? ''});
      if (resp.status == 200) {
        vehicleData.remove(item);
        AppConstants.showToast(message: '${item.name} deleted');
      }
    } finally {
      item.isDeleteButtonLoading.value = false;
    }
  }

  Future<void> getTransmissionTypes() async {
    GetTransmissionTypeResponseModel response =
        await ApiServices.getTransmissionTypes();
    transmissionTypes = response.data ?? [];
  }
}
