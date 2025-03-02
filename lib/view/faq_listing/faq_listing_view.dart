import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/faq/faq_model.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/helper/router.dart';
import '../empty_page/empty_page.dart';

import '../../controller/faq_listing/faq_listing_controller.dart';

class FaqListingScreen extends StatelessWidget {
  const FaqListingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "FAQs"),
        body: GetX<FaqListingController>(
          initState: (_) {},
          builder: (controller) {
            return controller.faqList.isEmpty
                ? EmptyPage(
                    text: "No Faq found for this session",
                  )
                : ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 15.sp,
                      vertical: 25.sp,
                    ),
                    children: controller.faqList
                        .map((topic) => FaqListingItem(faq: topic))
                        .toList());
          },
        ));
  }
}

class FaqListingItem extends StatelessWidget {
  final Faq faq;

  FaqListingItem({required this.faq});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.getFaqDetails(), arguments: faq),
      child: Container(
        padding: EdgeInsets.all(14.sp),
        margin: EdgeInsets.only(bottom: 15.sp),
        decoration: BoxDecoration(
          border: Border.all(color: context.theme.dividerColor, width: 1.5.sp),
          borderRadius: BorderRadius.circular(8.sp),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              faq.question ?? "",
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
            ),
            SvgPicture.asset(
              AppIcons.arrowRight,
              color: context.theme.iconTheme.color,
            )
          ],
        ),
      ),
    );
  }
}
