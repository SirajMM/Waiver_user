import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/home_view.dart';

import '../../../controller/home/home_controller.dart';

class GoingToDestinationBottomSheet extends StatelessWidget {
  const GoingToDestinationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Recenter(),
          Container(
            padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
            decoration: BoxDecoration(
              color: context.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(.1),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "${controller.driverName} is taking you to your destination",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 15.sp),

                    /// Driver info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              Text(
                                "${controller.driverName} ",
                                style: TextStyle(
                                  fontSize: 20.sp,
                                ),
                              ),
                              Icon(
                                Icons.star,
                                color: AppColors.yellow230,
                                size: 18.sp,
                              ),
                              Text(
                                "  ${controller.rating} ",
                                style: TextStyle(fontSize: 20.sp),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: controller.makePhoneCall,
                              child: CircleWithIcon(
                                height: 40.sp,
                                padding: EdgeInsets.all(5.sp),
                                color: AppColors.yellow230,
                                child: Icon(
                                  Icons.phone,
                                  color: AppColors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 5.sp),
                    Text(
                      "${controller.tripType}",
                      style: TextStyle(fontSize: 14.sp),
                    ),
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

                    /// Location details
                    Container(
                      padding: EdgeInsets.all(10.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.sp),
                        border: Border.all(
                          color: context.theme.indicatorColor.withOpacity(.5),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            children: [
                              SvgPicture.asset(AppIcons.currentLocationIcon,
                                  height: 30.sp),
                              SvgPicture.asset(AppIcons.mapLine),
                              SvgPicture.asset(AppIcons.pinLocationIcon,
                                  height: 30.sp),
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
                                  style: TextStyle(fontSize: 18),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                                Container(
                                  margin: EdgeInsets.symmetric(vertical: 10.sp),
                                  height: 1.sp,
                                  color: context.theme.indicatorColor
                                      .withValues(alpha: .5),
                                ),
                                Text(
                                  controller.endLocation.value,
                                  style: TextStyle(fontSize: 18),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.sp),

                    /// Help and Price section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        YellowButton(
                          onTap: () =>
                              Get.find<HomeController>().launchWhatsApp(),
                          text: "Help",
                          width: 220.sp,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Estimated price",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: context.theme.indicatorColor
                                    .withOpacity(.5),
                              ),
                            ),
                            Text(
                              "₹ ${controller.amount}",
                              style: TextStyle(
                                fontSize: 18.sp,
                              ),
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
