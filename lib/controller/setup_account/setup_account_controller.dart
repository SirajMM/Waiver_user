import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/setup_account/setup_account_model.dart';
import 'package:waiver_user/backend/parser/setup_account/setup_account_parser.dart';

class SetupAccountController extends GetxController {
  final SetupAccountParser parser;
  SetupAccountController({required this.parser});
  GlobalKey<FormState> formKeyforSetupAccount = GlobalKey();
  TextEditingController controllerName = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerReferral = TextEditingController();
  RxBool isAgreedToTermsAndConditions = false.obs;
  RxBool showTermsAndConditionsError = false.obs;
  final Uri url = Uri.parse('https://waiverapp.in/user-terms.html');

  List<GenderModel> genderList = [
    GenderModel(label: "Male", code: "M"),
    GenderModel(label: "Female", code: "F"),
    GenderModel(label: "Other", code: "O")
  ];
  GenderModel? selectedGender;
  Future<void> next() async {
    if (!isAgreedToTermsAndConditions.value) {
      showTermsAndConditionsError.value = true;
    } else if (formKeyforSetupAccount.currentState?.validate() ?? false) {
      Map<String, String> body = {
        "fullname": controllerName.text,
        "email": controllerEmail.text,
        "referral_code": controllerReferral.text,
        "gender": selectedGender!.code,
      };
      // SetupAccountResponseModel response =
      await ApiServices.registerAccount(body: body);
    } else {
      print("falseeeee");
    }
  }
}
