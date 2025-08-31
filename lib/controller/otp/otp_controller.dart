import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/log_in/login_model.dart';
import 'package:waiver_user/backend/model/otp/otp_model.dart';
import 'package:waiver_user/backend/parser/otp/otp_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class OtpController extends GetxController {
  final OtpParser parser;
  OtpController({required this.parser});
  @override
  Future<void> onInit() async {
    super.onInit();
    SmsAutoFill().listenForCode();
    try {
      ArgumentModelForOtpPage argument = Get.arguments;
      mobileNumber = argument.mobilePhoneNumber;
      mobileCode = argument.mobileCode;
    } catch (error) {
      Get.back();
    }
  }

  Future<void> resendOtp() async {
    try {
      Map<String, String> body = {
        "phone": mobileNumber.trim(),
        "code": mobileCode,
        "user_type": "CTR",
      };
      SendPhoneOtpResponseModel response = await ApiServices.sendPhoneOtp(body: body);
      AppConstants.showToast(message: response.message ?? "");
    } catch (error) {
      AppConstants.showToast(message: "OOPS Something went wrong");
    }
  }

  // GoogleSignInAccount? user;
  Rx<ShowTimerState> showTimer = ShowTimerState.timer.obs;
  Rx<DateTime> endTime = DateTime.now().add(const Duration(minutes: 1)).obs;

  // String userTypeCode = box.read(BoxConstants.userTypeCode);
  String mobileNumber = "";
  String mobileCode = "";
  TextEditingController code = TextEditingController();
  RxBool showIsOtpValid = false.obs;
  RxBool isButtonLoading = false.obs;

  Future<void> validateOtp() async {
    box.write(BoxKeys.userTypeCode, UserTypeCode.customer);
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    try {
      isButtonLoading.value = true;
      if (!showIsOtpValid.value) {
        showIsOtpValid.value = code.text.length != 6;
        Map<String, String> body = {
          "phone": mobileNumber,
          "otp": code.text,
          "code": mobileCode,
          "user_type": "CTR",
          "device_type": Platform.isAndroid ? "android" : "ios",
          "fcm_token": await (FirebaseMessaging.instance.getToken()) ?? "",
          "device_id": Platform.isAndroid
              ? ((await deviceInfo.androidInfo).id)
              : ((await deviceInfo.iosInfo).utsname.machine)
        };
        VerifyOtpResponseModel response = await ApiServices.phoneAuth(body: body);
        if (response.status == 200) {
          BoxKeys.userID = response.data?.id ?? '';
          BoxKeys.registerToken = response.data?.accessToken ?? '';
          // box.write(BoxKeys.token, BoxKeys.registerToken);
          if (response.data?.isDeleted ?? false) {
            AppConstants.showToast(
                message:
                    "This account has either been deleted or deactivated please contact driverifyindia@gmail.com");
          } else {
            if (response.data?.isRegistered ?? false) {
              box.write(BoxKeys.token, response.data?.accessToken);
              Get.offAllNamed(AppRoutes.getHome());
            } else {
              Get.offNamed(AppRoutes.getSetupAccount());
            }
          }
        } else {
          AppConstants.showToast(message: response.message ?? '');
        }
      }
    } catch (error, s) {
      AppConstants.handleError(error, s: s);
    } finally {
      isButtonLoading.value = false;
    }
  }
}
