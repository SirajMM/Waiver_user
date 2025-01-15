import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/controller/preference/preferences_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/view/error_page/error_page.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Preferences"),
        body: GetX<PreferencesController>(builder: (controller) {
          return controller.isLoading.value
              ? LoadingBarsAnimation()
              : controller.isError.value
                  ? ErrorPage()
                  : ListView(
                      padding: EdgeInsets.symmetric(horizontal: 15.sp),
                      children: [
                        SizedBox(height: 25.sp),
                        Text(
                          "Email",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow email for promotion & offers",
                          value: controller.allowEmailForPromotionAndOffers,
                          onTap: () => controller
                              .changeAllowEmailForPromotionAndOffers(),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow email for invoice",
                          value: controller.allowEmailForInvoice,
                          onTap: () => controller.changeAllowEmailForInvoice(),
                        ),
                        SizedBox(height: 25.sp),
                        Text(
                          "SMS & Whatsapp",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow SMS for invoice",
                          value: controller.allowSMSForInvoice,
                          onTap: () => controller.changeAllowSMSForInvoice(),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow SMS for promotion & offers",
                          value: controller.allowSMSForPromotionAndOffers,
                          onTap: () =>
                              controller.changeAllowSMSForPromotionAndOffers(),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow update to be sent on Whatsapp",
                          value: controller.allowUpdateToBeSentOnWhatsapp,
                          onTap: () =>
                              controller.changeAllowUpdateToBeSentOnWhatsapp(),
                        ),
                        SizedBox(height: 25.sp),
                        Text(
                          "Push Notification",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow push notification",
                          value: controller.allowPushNotification,
                          onTap: () => controller.changeAllowPushNotification(),
                        ),
                        SizedBox(height: 25.sp),
                        Text(
                          " Picture in Picture (PIP)",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                          ),
                        ),
                        SizedBox(height: 14.sp),
                        PreferenceListingItem(
                          text: "Allow push notification",
                          value: controller.allowPictureInPictureAccess,
                          onTap: () =>
                              controller.changeAllowPictureInPictureAccess(),
                        ),
                        SizedBox(height: 30.sp),
                      ],
                    );
        }));
  }
}

class PreferenceListingItem extends StatelessWidget {
  final String text;
  final RxBool value;
  final void Function() onTap;
  PreferenceListingItem({
    required this.text,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 6.sp),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.sp),
          border: Border.all(color: AppColors.grey155, width: 1.5.sp)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          GetX<PreferencesController>(
            builder: (controller) {
              return Checkbox(
                  value: value.value, onChanged: (value) => onTap());
            },
          )
        ],
      ),
    );
  }
}
