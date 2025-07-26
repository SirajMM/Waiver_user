import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';

import '../../backend/api/api_services/api_services.dart';
import '../../backend/model/refer/refer_model.dart';

class ReferScreen extends StatefulWidget {
  const ReferScreen({super.key});

  @override
  State<ReferScreen> createState() => _ReferScreenState();
}

class _ReferScreenState extends State<ReferScreen> {
  late Future<InviteFriendsResponse?> _referralCodeFuture;

  @override
  void initState() {
    super.initState();
    _referralCodeFuture = _fetchReferralCode();
  }

  Future<InviteFriendsResponse?> _fetchReferralCode() async {
    try {
      return await ApiServices.getReferralCode();
    } catch (e) {
      debugPrint("Error fetching referral code: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Refer Friends"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.sp),
        child: Column(
          children: [
            SizedBox(height: 30.sp),
            Image.asset(AppImages.referAFriend, height: 245.sp),
            SizedBox(height: 25.sp),
            Text(
              "Here’s ₹200 free on us!",
              style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 7.sp),
            Text(
              "Invite friends to waiver to earn cashback",
              style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40.sp),

            FutureBuilder<InviteFriendsResponse?>(
              future: _referralCodeFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CupertinoActivityIndicator();
                } else if (snapshot.hasError || snapshot.data == null) {
                  return Text(
                    "Failed to load referral code",
                    style: TextStyle(fontSize: 14.sp, color: AppColors.grey93),
                  );
                } else {
                  return Text(
                    "Your Referral Code: ${snapshot.data?.data.code}",
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                  );
                }
              },
            ),
            SizedBox(height: 20.sp),

            /// Bottom Button
            Expanded(child: SizedBox()), // Pushes the button to the bottom
            GreenButton(
              text: "Refer Now",
              onTap: () async {
                final referralCode = await _referralCodeFuture;
                SharePlus.instance.share(ShareParams(
                    title: "Refer a Friend",
                    text: "Use my referral code: ${referralCode?.data.code} to get ₹200 free!"));
              },
            ),
            SizedBox(height: 20.sp),
          ],
        ),
      ),
    );
  }
}
