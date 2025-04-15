import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/coupons/coupons_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/view/empty_page/empty_page.dart';
import 'package:waiver_user/view/error_page/error_page.dart';

import '../../backend/model/coupons/coupons_model.dart';

class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Coupons"),
        body: GetX<CouponsController>(
          builder: (controller) {
            return controller.isLoading.value
                ? const LoadingBarsAnimation()
                : controller.isError.value
                    ? ErrorPage()
                    : controller.couponData.isNotEmpty
                        ? ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            itemCount: controller.couponData.length,
                            itemBuilder: (context, index) =>
                                CouponWidget(item: controller.couponData[index]),
                            separatorBuilder: (context, index) => SizedBox(height: 10.h),
                          )
                        : EmptyPage(text: "No coupons found");
          },
        ));
  }
}

class CouponWidget extends StatelessWidget {
  final CouponData item;

  CouponWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      width: Get.width,
      child: Row(
        children: [
          Container(
            height: 40.sp,
            width: 40.sp,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.violet2),
            child: Center(
              child: Image.asset(
                height: 20.sp,
                AppIcons.couponIcon,
                color: AppColors.white,
              ),
            ),
          ),
          SizedBox(
            width: 12.sp,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? "",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
              ),
              Text(
                item.content ?? "",
                style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
              )
            ],
          )
        ],
      ),
    );
  }
}
