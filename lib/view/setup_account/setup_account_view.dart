import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waiver_user/backend/model/setup_account/setup_account_model.dart';
import 'package:waiver_user/controller/setup_account/setup_account_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/validators.dart';

class SetupAccountScreen extends StatelessWidget {
  const SetupAccountScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final SetupAccountController setupAccountController = Get.find();
    return Scaffold(
        appBar: CustomAppBar(title: ''),
        resizeToAvoidBottomInset: false,
        bottomSheet: Container(
            margin: EdgeInsets.fromLTRB(15.sp, 0, 15.sp, 30.sp),
            height: 52.sp,
            child: GreenButton(
              text: "Register",
              onTap: () => setupAccountController.next(),
            )),
        body: Form(
          key: setupAccountController.formKeyforSetupAccount,
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(horizontal: 15.sp),
            children: [
              SizedBox(
                height: 25.sp,
              ),
              Text(
                "Verified. Final step: Form filling",
                style: TextStyle(
                    color: context.theme.textTheme.titleLarge!.color,
                    height: 1,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: 14.sp,
              ),
              Text(
                "Your name helps drivers identify you.\r\nAn email address lets us share receipts.",
                style: TextStyle(
                    color: AppColors.grey93,
                    fontSize: 16.sp,
                    height: 1,
                    fontWeight: FontWeight.w200),
              ),
              SizedBox(
                height: 25.sp,
              ),
              const NameTextField(),
              SizedBox(
                height: 16.sp,
              ),
              const EmailTextField(),
              SizedBox(
                height: 16.sp,
              ),
              AppDropDownFormField(
                header: 'Gender',
                placeHolder: 'Gender',
                itemList: setupAccountController.genderList,
                onChange: (GenderModel? gender) {
                  setupAccountController.selectedGender = gender;
                },
                value: setupAccountController.selectedGender,
                label: (GenderModel gender) => gender.label,
              ),
              SizedBox(
                height: 16.sp,
              ),
              AppTextFormField(
                controller: setupAccountController.controllerReferral,
                header: "",
                // key: setupAccountController.formKeyforSetupAccount,
                placeHolder: "Referral Code (Optional)",
              ),
              SizedBox(
                height: 16.sp,
              ),
              Row(
                children: [
                  GetX<SetupAccountController>(builder: (controller) {
                    return Checkbox(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        value: controller.isAgreedToTermsAndConditions.value,
                        onChanged: (isAgreed) {
                          controller.isAgreedToTermsAndConditions.value =
                              !controller.isAgreedToTermsAndConditions.value;
                          controller.showTermsAndConditionsError.value = false;
                        });
                  }),
                  SizedBox(
                    width: 5.sp,
                  ),
                  GestureDetector(
                    onTap: () {
                      launchUrl(setupAccountController.url);
                    },
                    child: RichText(
                        text: TextSpan(
                            text: "I agree to the ",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: AppColors.grey93,
                            ),
                            children: [
                          TextSpan(
                              text: "Terms and Condition",
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.blue,
                              ))
                        ])),
                  )
                ],
              ),
              GetX<SetupAccountController>(builder: (controller) {
                return controller.showTermsAndConditionsError.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Please agree to Terms and Conditions",
                            style: TextStyle(
                                fontSize: 14.sp, color: AppColors.red),
                          ),
                        ],
                      )
                    : SizedBox();
              })
            ],
          ),
        ));
  }
}

class NameTextField extends StatelessWidget {
  const NameTextField({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final SetupAccountController setupAccountController = Get.find();
    return TextFormField(
      // key: setupAccountController.formKeyforSetupAccount,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: setupAccountController.controllerName,
      keyboardType: TextInputType.name,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z ]'))],
      smartDashesType: SmartDashesType.enabled,
      maxLines: 1,

      decoration: InputDecoration(
        isDense: false,
        hintText: "Full Name",
        hintStyle: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
        counterText: "",
        contentPadding:
            EdgeInsets.symmetric(horizontal: 15.sp, vertical: 13.sp),
        filled: true,
        fillColor: context.theme.primaryColor,
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.red)),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
      ),
    );
  }
}

class EmailTextField extends StatelessWidget {
  const EmailTextField({super.key});

  @override
  Widget build(BuildContext context) {
    final SetupAccountController setupAccountController = Get.find();
    return TextFormField(
      // key: setupAccountController.formKeyforSetupAccount,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: setupAccountController.controllerEmail,
      keyboardType: TextInputType.emailAddress,
      validator: (value) => Validators.isEMail(
        value: value,
      ),

      smartDashesType: SmartDashesType.enabled,
      maxLines: 1,
      maxLength: 320,
      decoration: InputDecoration(
        isDense: false,
        hintText: "Email",
        hintStyle: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
        counterText: "",
        contentPadding:
            EdgeInsets.symmetric(horizontal: 15.sp, vertical: 13.sp),
        filled: true,
        fillColor: context.theme.primaryColor,
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.red)),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
        disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.sp),
            borderSide: BorderSide(color: AppColors.grey155)),
      ),
    );
  }
}
