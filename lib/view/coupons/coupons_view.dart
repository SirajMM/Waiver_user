import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/coupons/coupons_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';

import '../../backend/model/coupons/coupons_model.dart';

class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Coupons"),
        body: GetX<CouponsController>(
          builder: (controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: controller.couponData
                  .map((element) => CouponWidget(item: element))
                  .toList(),
            );
          },
        ));
  }
}

class CouponWidget extends StatelessWidget {
  CouponData item;

  CouponWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 67.sp,
      decoration: BoxDecoration(
        color: AppColors.grey249,
        borderRadius: BorderRadius.circular(15),
      ),
      width: Get.width,
      margin: EdgeInsets.all(24.sp),
      padding: EdgeInsets.symmetric(horizontal: 16.sp),
      child: Row(
        children: [
          Container(
            height: 40.sp,
            width: 40.sp,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: AppColors.violet2),
            child: Center(
              child: Image.asset(
                height: 20.sp,
                AppIcons.discountIcon,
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
                item.title ?? "",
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
