import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';

import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

import '../../controller/faq/faq_controller.dart';
import '../../backend/model/faq/faq_model.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "FAQs"),
        body: GetX<FaqController>(builder: (controller) {
          return controller.isLoading.value
              ? LoadingBarsAnimation()
              : controller.isError.value
                  ? ErrorPage()
                  : controller.faqTopics.isEmpty
                      ? EmptyPage(
                          text: "No Faq found for this session",
                        )
                      : ListView(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.sp,
                            vertical: 25.sp,
                          ),
                          children: controller.faqTopics
                              .map((topic) => FaqTopicListingItem(faq: topic))
                              .toList());
        }));
  }
}

class FaqTopicListingItem extends StatelessWidget {
  final FaqModel faq;
  FaqTopicListingItem({required this.faq});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.getFaqListing(), arguments: faq.faqs),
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
              faq.title ?? "",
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
