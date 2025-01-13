import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
      padding: EdgeInsets.all(40.sp),
      decoration: BoxDecoration(
          gradient: LinearGradient(
        colors: [AppColors.yellow230, AppColors.yellow230],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      )),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 70.sp,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                AppIcons.appLogo,
                color: AppColors.black,
              ),
              const SizedBox(
                width: 2,
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 7),
                child: SvgPicture.asset(
                  AppIcons.waiverText,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
          Image.asset(
            AppIcons.fromDriverify,
            height: 50.sp,
            color: AppColors.black,
          )
          //TODO
          //replace with svg
        ],
      ),
    ));
  }
}
