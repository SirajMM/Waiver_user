import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/parser/log_in/login_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/helper/router.dart';

import '../../backend/model/log_in/login_model.dart';

class LoginController extends GetxController {
  final LoginParser parser;
  LoginController({required this.parser});
  @override
  void onInit() {
    selectedCountry = countryList[0];
    super.onInit();
  }

  RxBool isButtonLoading = false.obs;
  TextEditingController controllerPhoneNumber = TextEditingController();

  GlobalKey<FormState> formKeyForLoginPage = GlobalKey();

  CountryModel? selectedCountry;
  List<CountryModel> countryList = <CountryModel>[
    CountryModel(image: AppImages.indiaFlag, name: "India", mobileCode: '+91')
  ];

  Future<void> sendPhoneOtp() async {
    if (formKeyForLoginPage.currentState?.validate() ?? false) {
      try {
        isButtonLoading.value = true;
        Map<String, String> body = {
          "phone": controllerPhoneNumber.text.trim(),
          "code": selectedCountry?.mobileCode ?? "",
          "user_type": "CTR",
          "hash_key": await SmsAutoFill().getAppSignature,
        };
        SendPhoneOtpResponseModel response =
            await ApiServices.sendPhoneOtp(body: body);
        if (response.status == 200) {
          Get.toNamed(AppRoutes.getOtpRoute(),
              arguments: ArgumentModelForOtpPage(
                mobileCode: selectedCountry?.mobileCode ?? "",
                mobilePhoneNumber: controllerPhoneNumber.text.trim(),
                // user: Get.arguments
              ));
          AppConstants.showToast(message: response.message ?? "Success");
        } else {
          AppConstants.showToast(message: response.message ?? "Failed");
        }
      } on HttpException catch (e) {
        AppConstants.showToast(message: e.message);
      } catch (error) {
        log('', error: error);
        AppConstants.showToast(message: "OOPS Something went Wrong");
      } finally {
        isButtonLoading.value = false;
      }
    }
  }
}
