import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:waiver_user/backend/parser/sign_in/signin_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/helper/router.dart';

class SignInController extends GetxController {
  final SignInParser parser;
  SignInController({required this.parser});
  @override
  void onInit() {
    userType = "CTR";

    super.onInit();
  }

  RxBool isGoogleLoginLoading = false.obs;

  loginWithGoogle() async {
    try {
      isGoogleLoginLoading.value = true;
      GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser != null) {
        Get.toNamed(AppRoutes.getLoginRoute(), arguments: googleUser);
      } else {
        AppConstants.showToast(
            message: "OOPS there was some issue with google login"
                " please try again or select Continue With Phone Number ");
      }
    } catch (error) {
      AppConstants.showToast(message: "OOPS Some thing went wrong");
    } finally {
      isGoogleLoginLoading.value = false;
    }
  }

  String userType = "";
}
