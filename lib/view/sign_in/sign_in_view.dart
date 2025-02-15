import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/helper/router.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  void _preloadImage() {
    precacheImage(AssetImage(AppImages.loginBackground), context);
  }

  @override
  void didChangeDependencies() {
    _preloadImage();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage(
                  AppImages.loginBackground,
                ),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter)),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            WelcomeContainer(),
          ],
        ),
      ),
    );
  }
}

class WelcomeContainer extends StatelessWidget {
  const WelcomeContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.sp),
            topRight: Radius.circular(15.sp),
          )),
      padding: EdgeInsets.all(24.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Welcome",
            style: TextStyle(
                color: AppColors.black, height: 1, fontSize: 24.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(
            height: 14.sp,
          ),
          Text(
            "Hassle-free travel with Waiver. Let us simplify your journey",
            style: TextStyle(
                color: AppColors.grey93, fontSize: 16.sp, height: 1, fontWeight: FontWeight.w200),
          ),
          SizedBox(
            height: 25.sp,
          ),
          GreenButton(
            text: "Continue with Phone Number",
            onTap: () => Get.toNamed(AppRoutes.getLoginRoute()),
          ),
          SizedBox(
            height: 16.sp,
          ),
          // GetX<SignInController>(builder: (controller) {
          //   return WhiteButton(
          //     icon: SvgPicture.asset(AppIcons.google),
          //     text: "Continue with Google",
          //     isLoading: controller.isGoogleLoginLoading.value,
          //     onTap: () => controller.loginWithGoogle(),
          //   );
          // }),
        ],
      ),
    );
  }
}
