import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';

import '../../controller/refer/refer_controller.dart';

class ReferScreen extends GetView<ReferController> {
  const ReferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Refer Friends"),
      body: SafeArea(
        bottom: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.sp),
          child: Obx(() {
            final data = controller.referralData;

            if (data == null) {
              if (controller.isLoading.value) {
                return Center(child: LoadingAnimationDots());
              }
              return Center(
                child: Text(
                  "Failed to load referral details",
                  style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
                ),
              );
            }

            return Column(
              children: [
                SizedBox(height: 30.sp),

                Image.asset(AppImages.referAFriend, height: 245.sp),

                SizedBox(height: 25.sp),

                /// Title from API
                Text(
                  data.topic ?? "",
                  style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 7.sp),

                /// Subtitle from API
                Text(
                  data.subTopic ?? "",
                  style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40.sp),

                /// Referral Code
                Text(
                  "Your Referral Code: ${data.code ?? ""}",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                ),

                SizedBox(height: 20.sp),

                const Spacer(),

                /// Share Button
                GreenButton(
                  text: "Refer Now",
                  onTap: () => controller.shareCode(),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
