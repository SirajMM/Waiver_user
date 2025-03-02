import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/user_heip/user_help_model.dart';
import 'package:waiver_user/controller/user_heip/user_help_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/empty_page/empty_page.dart';
import 'package:waiver_user/view/error_page/error_page.dart';

class UserHelpScreen extends StatelessWidget {
  const UserHelpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Help"),
        body: GetX<HelpController>(builder: (controller) {
          return controller.isLoading.value
              ? LoadingBarsAnimation()
              : controller.isError.value
                  ? ErrorPage()
                  : controller.helpCategories.isNotEmpty
                      ? ListView(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.sp, vertical: 25.sp),
                          children: controller.helpCategories
                              .map((helpCategory) =>
                                  HelpListingItem(helpCategory: helpCategory))
                              .toList(),
                        )
                      : EmptyPage(
                          text: "No data found",
                        );
        }));
  }
}

class HelpListingItem extends StatelessWidget {
  final HelpCategory helpCategory;

  HelpListingItem({required this.helpCategory});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.getFaq(), arguments: helpCategory.id),
      child: Container(
        margin: EdgeInsets.only(bottom: 20.sp),
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 6.sp),
        decoration: BoxDecoration(
            border:
                Border.all(color: context.theme.dividerColor, width: 1.5.sp),
            borderRadius: BorderRadius.circular(8.sp)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleWithIcon(
                    height: 43.sp,
                    color: AppColors.grey249,
                    child: AppNetworkImage(
                      imageUrl: helpCategory.icon ?? "",
                      height: 25.sp,
                      width: 25.sp,
                    )),
                SizedBox(
                  width: 12.sp,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      helpCategory.title ?? "",
                      style: TextStyle(
                          fontSize: 14.sp, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(
                      height: 2.sp,
                    ),
                    Text(
                      helpCategory.content ?? "",
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                )
              ],
            ),
            Container(
                padding: EdgeInsets.only(right: 8.sp),
                child: SvgPicture.asset(
                  AppIcons.arrowRight,
                  color: context.theme.iconTheme.color,
                ))
          ],
        ),
      ),
    );
  }
}
