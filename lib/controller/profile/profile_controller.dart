import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/backend/parser/profile/profile_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

class ProfileController extends GetxController implements GetxService {
  final ProfileParser parser;
  ProfileController({required this.parser});
  @override
  Future<void> onInit() async {
    super.onInit();

    try {
      isLoading.value = true;

      await getProfile();

      isError.value = false;
    } catch (error) {
      isError.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  TextEditingController controllerProfile = TextEditingController();
  TextEditingController controllerName = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerDateOfBirth = TextEditingController();
  TextEditingController controllerVehicleName = TextEditingController();
  TextEditingController controllerVehicleNumber = TextEditingController();
  RxList<VehicleData> vehicleData = <VehicleData>[].obs;
  Rx<ProfileData> profileData = ProfileData().obs;
  var listType = ['Suv', 'Sedan', 'Hatchback'].obs;
  var selected = Rx<String?>(null);
  var isChecked = false.obs;

  void toggleChecked(bool value) {
    isChecked.value = value;
  }

  void setSelected(String newValue) {
    selected.value = newValue;
  }

  Future<void> getVehicles() async {
    GetVehicles response = await ApiServices.getVehicles();
    if (response.status == 200) {
      vehicleData.value = response.data ?? [];
    }
  }

  Future<void> getProfile() async {
    try {
      GetProfileResponseModel response = await ApiServices.getProfile();
      if (response.status == 200) {
        profileData.value = response.data ?? ProfileData();
      }
    } catch (e) {
      AppConstants.handleError(e);
    }
  }

  Future<void> editProfile() async {
    try {
      isLoading.value = true;
      EditProfileResponseModel response = await ApiServices.editProfile(body: {
        "fullname": controllerName.text.toUpperCase(),
      });
      if (response.status == 200) {
        Get.back();
        getProfile();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editProfileEmail() async {
    try {
      isLoading.value = true;
      EditProfileResponseModel response = await ApiServices.editProfile(body: {
        "email": controllerEmail.text,
      });
      if (response.status == 200) {
        Get.back();
        getProfile();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> editProfileDob() async {
    try {
      isLoading.value = true;
      EditProfileResponseModel response = await ApiServices.editProfile(body: {
        "dob": controllerDateOfBirth.text
            .changeDateFormat(fromFormat: "dd / MMM / yyy", toFormat: "yyy-MM-dd")
      });
      log('res $response');
      if (response.status == 200) {
        Get.back();
        getProfile();
      }
    } finally {
      isLoading.value = false;
    }
  }
}
