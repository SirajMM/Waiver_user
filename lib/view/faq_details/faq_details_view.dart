import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:waiver_user/core/widgets/app_bar.dart';
import 'faq_details_controller.dart';

class FaqDetailsScreen extends StatelessWidget {
  const FaqDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "FAQs"),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 25.sp),
          children: [
            Text(
              FaqDetailsController.to.question,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp),
            ),
            SizedBox(
              height: 16.sp,
            ),
            Text(
              FaqDetailsController.to.answer,
              style: TextStyle(fontSize: 12.sp),
            ),
          ],
        ));
  }
}
