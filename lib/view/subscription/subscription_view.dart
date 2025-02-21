import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/backend/model/subscrption/subscription_model.dart';
import 'package:waiver_user/controller/subscrption/subscription_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Selection"),
      body: GetX<SubscriptionController>(
        builder: (controller) {
          if (controller.isLoading.value) {
            return const LoadingBarsAnimation();
          } else if (controller.isError.value) {
            return const ErrorPage();
          } else if (controller.subData.isEmpty) {
            return EmptyPage(
              text: "No planes found for this user",
            );
          } else {
            return ListView(
              children: [
                SizedBox(
                  height: 24.sp,
                ),
                Column(
                  children: controller.subData
                      .map((element) => SubscriptionWidget(
                            item: element,
                          ))
                      .toList(),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

class SubscriptionWidget extends StatelessWidget {
  final SubscriptionTypeData item;

  SubscriptionWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      margin: EdgeInsets.symmetric(horizontal: 24.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.grey229),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: Get.width,
            height: 52.sp,
            decoration: BoxDecoration(
              color: AppColors.grey249,
              border: Border(
                bottom: BorderSide(color: AppColors.grey229),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(16.sp),
              child: Text(
                item.name ?? "",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
              ),
            ),
          ),
          Image.asset(AppImages.subImage),
        ],
      ),
    );
  }
}
