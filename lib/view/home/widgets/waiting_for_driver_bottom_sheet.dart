import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/home_view.dart';

class WaitingForDriverBottomSheet extends StatelessWidget {
  const WaitingForDriverBottomSheet({super.key});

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
                  color: AppColors.black.withValues(alpha: .1),
                  offset: Offset(3, 3),
                  blurRadius: 5,
                  spreadRadius: 5,
                )
              ],
              borderRadius: BorderRadius.vertical(top: Radius.circular(10.sp)),
            ),
            child: Column(
              children: [
                Text(
                  "Your ${homeController.tripType} will be arriving soon",
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 15.sp),

                /// Driver Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: homeController.driverName ?? "",
                            style: TextStyle(fontSize: 20.sp),
                          ),
                          WidgetSpan(
                            child: Padding(
                              padding: EdgeInsets.only(left: 5.sp),
                              child: Icon(Icons.star,
                                  color: AppColors.yellow230, size: 20.sp),
                            ),
                          ),
                          TextSpan(
                            text: "  ${homeController.rating ?? 0}",
                            style: TextStyle(fontSize: 20.sp),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: homeController.makePhoneCall,
                          child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone,
                                color: AppColors.black, size: 22.sp),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // SizedBox(height: 5.sp),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text("${homeController.tripType}")),

                SizedBox(height: 20.sp),

                /// Locations
                Container(
                  padding: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color:
                            context.theme.indicatorColor.withValues(alpha: .5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          SvgPicture.asset(AppIcons.pinLocationIcon,
                              height: 30.sp),
                          SvgPicture.asset(AppIcons.mapLine),
                          SvgPicture.asset(AppIcons.currentLocationIcon,
                              height: 30.sp),
                        ],
                      ),
                      SizedBox(width: 10.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              homeController.endLocation ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 10.sp),
                              height: 1.sp,
                              color: context.theme.indicatorColor
                                  .withValues(alpha: .5),
                            ),
                            Text(
                              homeController.startLocation ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.sp),

                /// Help & Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    YellowButton(
                      onTap: () => Get.toNamed(AppRoutes.tripHelp),
                      text: "Help",
                      width: 220.sp,
                    ),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "Estimated price\n",
                            style: TextStyle(
                                fontSize: 12.sp,
                                color: context.theme.indicatorColor
                                    .withOpacity(.5)),
                          ),
                          TextSpan(
                            text: "₹ ${homeController.amount ?? ""}",
                            style: TextStyle(fontSize: 18.sp),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
