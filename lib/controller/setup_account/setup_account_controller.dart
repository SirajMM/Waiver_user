import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/setup_account/setup_account_model.dart';
import 'package:waiver_user/backend/parser/setup_account/setup_account_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';

import '../../main.dart';

class SetupAccountController extends GetxController {
  final SetupAccountParser parser;
  SetupAccountController({required this.parser});
  GlobalKey<FormState> formKeyforSetupAccount = GlobalKey();
  TextEditingController controllerName = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerReferral = TextEditingController();
  RxBool isAgreedToTermsAndConditions = false.obs;
  RxBool showTermsAndConditionsError = false.obs;
  RxBool isLoading = false.obs;
  final Uri url = Uri.parse('https://waiverapp.in/user-terms.html');

  List<GenderModel> genderList = [
    GenderModel(label: "Male", code: "M"),
    GenderModel(label: "Female", code: "F"),
    GenderModel(label: "Other", code: "O")
  ];
  GenderModel? selectedGender;
  Future<void> next() async {
    try {
      if (!isAgreedToTermsAndConditions.value) {
        showTermsAndConditionsError.value = true;
      } else if (formKeyforSetupAccount.currentState?.validate() ?? false) {
        isLoading.value = true;
        Map<String, String> body = {
          "fullname": controllerName.text.trim().toUpperCase(),
          // Email is optional; an empty string is sent when left blank.
          "email": controllerEmail.text.trim(),
          "referral_code": controllerReferral.text,
          "gender": selectedGender?.code ?? "",
        };
        // SetupAccountResponseModel response =
        final response = await ApiServices.registerAccount(body: body);
        if (response.status == 200) {
          box.write(BoxKeys.token, BoxKeys.registerToken);
          if (!await Location().serviceEnabled()) {
            Get.offAllNamed(AppRoutes.getLocation());
          } else {
            Get.offAllNamed(AppRoutes.getHome());
          }
        }
      } else {
        AppConstants.showToast(message: 'Fill all the mandatory fields');
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      isLoading.value = false;
    }
  }
}
