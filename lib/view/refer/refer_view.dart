import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';

class ReferScreen extends StatelessWidget {
  const ReferScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Refer Friends"),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.sp),
          child: Column(
            children: [
              SizedBox(
                height: 30.sp,
              ),
              Image.asset(
                AppImages.referAFriend,
                height: 245.sp,
              ),
              SizedBox(
                height: 25.sp,
              ),
              Text(
                "Here’s ₹200 free on us!",
                style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 7.sp,
              ),
              Text(
                "Invite friends to waiver to earn cashback",
                style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 40.sp,
              ),
              Spacer(),
              GreenButton(
                text: "Refer Now",
                onTap: () => Share.share("Referral Link"),
              ),
              SizedBox(height: 20.sp),
            ],
          ),
        ));
  }
}
