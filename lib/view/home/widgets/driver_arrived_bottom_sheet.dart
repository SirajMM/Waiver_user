import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/view/home/widgets/recenter_button.dart';

class DriverArrivedBottomSheet extends StatelessWidget {
  const DriverArrivedBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10.sp), // Adds spacing
          Recenter(),
          Container(
            padding: EdgeInsets.only(
              left: 20.sp,
              right: 20.sp,
              top: 20.sp,
              bottom: MediaQuery.paddingOf(context).bottom + 20.sp,
            ),
            decoration: BoxDecoration(
              color: context.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: .1),
                  offset: Offset(3, 3),
                  blurRadius: 5,
                  spreadRadius: 5,
                ),
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              ),
            ),
            child: GetX<HomeController>(
              builder: (controller) {
                return Column(
                  mainAxisSize: MainAxisSize.min, // Prevents overflow
                  children: [
                    // Ride OTP Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 190.sp,
                          child: Text(
                            "Your ride OTP is",
                            textAlign: TextAlign.start,
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Row(
                          children: controller.otp
                              .toString()
                              .split("")
                              .map((e) => Container(
                                    margin: EdgeInsets.symmetric(horizontal: 2.sp),
                                    alignment: Alignment.center,
                                    width: 20.sp,
                                    height: 25.sp,
                                    decoration: BoxDecoration(
                                      color: AppColors.yellow230,
                                      borderRadius: BorderRadius.circular(5.sp),
                                      border: Border.all(
                                          color: context.theme.tabBarTheme.indicatorColor!
                                              .withValues(alpha: .5)),
                                    ),
                                    child: Text(
                                      e,
                                      style: TextStyle(color: AppColors.black),
                                    ),
                                  ))
                              .toList(),
                        )
                      ],
                    ),

                    SizedBox(height: 15.sp),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "${controller.driverName}  ",
                            style: TextStyle(fontSize: 20.sp),
                            softWrap: true,
                          ),
                        ),
                        Icon(Icons.star, color: AppColors.yellow230),
                        Text(
                          " ${controller.rating} ",
                          style: TextStyle(
                              fontSize: 20.sp, color: context.theme.tabBarTheme.indicatorColor),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () => controller.makePhoneCall(),
                          child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone, color: AppColors.black),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.sp),
                    Align(alignment: Alignment.centerLeft, child: Text("${controller.tripType}")),

                    SizedBox(height: 10.sp),
                    Row(
                      children: [
                        Icon(Icons.timelapse),
                        SizedBox(width: 5),
                        Text(controller.duration.value),
                        SizedBox(width: 10),
                        Icon(Icons.add_road),
                        SizedBox(width: 5),
                        Text("${controller.distance.value} Km")
                      ],
                    ),
                    SizedBox(height: 20.sp),

                    // Location Box
                    Container(
                      padding: EdgeInsets.all(10.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.sp),
                        border: Border.all(
                            color: context.theme.tabBarTheme.indicatorColor!.withValues(alpha: .5)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            children: [
                              SvgPicture.asset(AppIcons.currentLocationIcon, height: 30.sp),
                              SvgPicture.asset(AppIcons.mapLine),
                              SvgPicture.asset(AppIcons.pinLocationIcon, height: 30.sp),
                            ],
                          ),
                          SizedBox(width: 10.sp),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  controller.startLocation.value,
                                  style: TextStyle(fontSize: 17),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Container(
                                  margin: EdgeInsets.symmetric(vertical: 10.sp),
                                  height: 1.sp,
                                  color: context.theme.tabBarTheme.indicatorColor?.withValues(alpha: .5),
                                ),
                                Text(
                                  controller.endLocation.value,
                                  style: TextStyle(fontSize: 17),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.sp),

                    // Bottom Buttons and Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        YellowButton(
                          onTap: () => Get.find<HomeController>().launchWhatsApp(),
                          text: "Help",
                          width: 220.sp,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "Estimated price",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: context.theme.tabBarTheme.indicatorColor?.withValues(alpha: .5),
                              ),
                            ),
                            Text(
                              "₹ ${controller.amount} ",
                              style: TextStyle(fontSize: 18.sp),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
