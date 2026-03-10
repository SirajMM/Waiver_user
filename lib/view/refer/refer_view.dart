import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';

import '../../backend/api/api_services/api_services.dart';
import '../../backend/model/refer/refer_model.dart';
import '../../controller/refer/refer_controller.dart';

class ReferScreen extends StatefulWidget {
  const ReferScreen({super.key});

  @override
  State<ReferScreen> createState() => _ReferScreenState();
}

class _ReferScreenState extends State<ReferScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Refer Friends"),
      body: SafeArea(
        bottom: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.sp),
          child: GetX<ReferController>(
            builder: (value) {
              return FutureBuilder<InviteFriendsResponse?>(
                future: value.referralCodeFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: LoadingAnimationDots());
                  }

                  if (snapshot.hasError || snapshot.data == null) {
                    return Center(
                      child: Text(
                        "Failed to load referral details",
                        style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
                      ),
                    );
                  }

                  final data = snapshot.data!.data;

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
                        "Your Referral Code: ${data.code}",
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                      ),

                      SizedBox(height: 20.sp),

                      Spacer(),

                      /// Share Button
                      GreenButton(
                        text: "Refer Now",
                        onTap: () {
                          SharePlus.instance.share(
                            ShareParams(
                              title: "Refer a Friend",
                              text: "Use my referral code: ${data.code} to get ₹200 free!",
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
