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
    print(homeController.driverName);
    print("homeController.driverName");
    return ListView(
      shrinkWrap: true,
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
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                "Your ${homeController.tripType} will be arriving soon",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: 15.sp,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: homeController.driverName ?? "",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                    WidgetSpan(
                        child: Icon(
                      Icons.star,
                      color: AppColors.yellow230,
                    )),
                    TextSpan(
                        text: "  ${homeController.rating ?? 0} ",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                  ])),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeController.makePhoneCall();
                        },
                        child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone)),
                      ),
                      SizedBox(
                        width: 15.sp,
                      ),
                      // CircleWithIcon(
                      //     height: 40.sp,
                      //     padding: EdgeInsets.all(5.sp),
                      //     child: Icon(Icons.message),
                      //     color: AppColors.yellow230),
                    ],
                  ),
                ],
              ),
              Text("${homeController.tripType}"),
              SizedBox(
                height: 20.sp,
              ),
              Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color: context.theme.indicatorColor.withOpacity(.5))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SvgPicture.asset(
                          AppIcons.pinLocationIcon,
                          height: 30.sp,
                        ),
                        SvgPicture.asset(AppIcons.mapLine),
                        SvgPicture.asset(
                          AppIcons.currentLocationIcon,
                          height: 30.sp,
                        )
                      ],
                    ),
                    SizedBox(
                      width: 280.sp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            homeController.startLocation ?? "",
                            textAlign: TextAlign.start,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Container(
                              width: 250.sp,
                              margin: EdgeInsets.symmetric(vertical: 14.sp),
                              height: 1.sp,
                              color:
                                  context.theme.indicatorColor.withOpacity(.5)),
                          Text(homeController.endLocation ?? "",
                              overflow: TextOverflow.ellipsis, maxLines: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  YellowButton(
                    onTap: () {
                      Get.toNamed(AppRoutes.tripHelp);
                    },
                    text: "Help",
                    width: 220.sp,
                  ),
                  SizedBox(
                    width: 20.sp,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "Estimated price\n",
                        style: TextStyle(
                            fontSize: 12.sp,
                            color:
                                context.theme.indicatorColor.withOpacity(.5))),
                    TextSpan(
                        text: "₹ ${homeController.amount ?? ""} ",
                        style:
                            TextStyle(fontSize: 18.sp, color: AppColors.black))
                  ])),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}
