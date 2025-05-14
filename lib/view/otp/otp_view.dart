import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:waiver_user/controller/otp/otp_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';

import '../../core/widgets/app_buttons.dart';
import '../count_down/count_down_view.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OtpController otpController = Get.find();
    return Scaffold(
        appBar: CustomAppBar(title: ""),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 15.sp),
          shrinkWrap: true,
          children: [
            SizedBox(
              height: 25.sp,
            ),
            Text(
              "Verify it’s you",
              style: TextStyle(
                  height: 1, fontSize: 24.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(
              height: 14.sp,
            ),
            Text(
              "We send a code to ( ${otpController.mobileCode} ${otpController.mobileNumber} ).Enter it here to verify your identity",
              style: TextStyle(
                  color: AppColors.grey93,
                  fontSize: 16.sp,
                  height: 1,
                  fontWeight: FontWeight.w200),
            ),
            SizedBox(
              height: 30.sp,
            ),
            TextFieldPinAutoFill(
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.sp),
                    borderSide: BorderSide(color: AppColors.grey155)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.sp),
                    borderSide: BorderSide(color: AppColors.grey155)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.sp),
                    borderSide: BorderSide(color: AppColors.grey155)),
                disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.sp),
                    borderSide: BorderSide(color: AppColors.grey155)),
              ),
              currentCode: otpController.code.text,
              onCodeSubmitted: (code) {
                if (code.length == 6) {
                  otpController.code.text = code;
                  otpController.validateOtp();
                }
              },
              onCodeChanged: (code) {
                if (code.length == 6) {
                  otpController.code.text = code;
                  otpController.validateOtp();
                }
              },
              codeLength: 6,
            ),
            GetX<OtpController>(builder: (controller) {
              return controller.showIsOtpValid.value
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 10.sp,
                        ),
                        Text(
                          "Please enter full Otp",
                          style:
                              TextStyle(fontSize: 14.sp, color: AppColors.red),
                        ),
                      ],
                    )
                  : SizedBox.shrink();
            }),
            SizedBox(
              height: 50.sp,
            ),
            GetX<OtpController>(builder: (controller) {
              return ResendOtp(
                  timerState: controller.showTimer.value,
                  onTap: () {
                    otpController.showTimer.value = ShowTimerState.timer;
                    otpController.endTime.value =
                        DateTime.now().add(const Duration(seconds: 30));
                    otpController.resendOtp();
                  },
                  onEnd: () =>
                      otpController.showTimer.value = ShowTimerState.text);
            }),
            SizedBox(
              height: 50.sp,
            ),
            GetX<OtpController>(builder: (controller) {
              return GreenButton(
                text: "Verify",
                isLoading: controller.isButtonLoading.value,
                onTap: () => otpController.validateOtp(),
              );
            })
          ],
        ));
  }
}

class ResendOtp extends StatelessWidget {
  final ShowTimerState timerState;
  final void Function()? onTap;
  final void Function()? onEnd;

  const ResendOtp(
      {super.key, required this.timerState, this.onTap, this.onEnd});

  @override
  Widget build(BuildContext context) {
    final OtpController otpController = Get.find();
    switch (timerState) {
      case ShowTimerState.timer:
        return AppCountDown(
          text: "Resend OTP in",
          endDate: otpController.endTime.value,
          onEnd: onEnd,
        );

      case ShowTimerState.text:
        return GestureDetector(
            onTap: onTap,
            child: Text("Resend Otp",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.blue, fontSize: 15.sp)));

      case ShowTimerState.loading:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
                height: 25.sp,
                width: 25.sp,
                child: CircularProgressIndicator(color: AppColors.black)),
          ],
        );
    }
  }
}
