import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/side_menu/left_menu_model.dart';
import 'package:waiver_user/controller/side_menu/left_menu_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/helper/router.dart';

class LeftMenu extends StatelessWidget {
  const LeftMenu({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(LeftMenuController(parser: Get.find()));

    final LeftMenuController leftMenuController = Get.find();
    return Container(
      width: Get.width * .7,
      height: Get.height,
      padding: EdgeInsets.symmetric(horizontal: 25.sp),
      decoration: BoxDecoration(
        color: context.theme.primaryColor,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          SizedBox(height: 20.sp),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              BackArrow(onTap: () => Scaffold.of(context).closeDrawer()),
              // GetBuilder<LeftMenuController>(
              //   builder: (controller) {
              //     return IconButton(
              //         onPressed: () {
              //           controller.changeDarkMode();
              //         },
              //         icon: Icon(
              //           Get.isDarkMode ? Icons.sunny : Icons.dark_mode,
              //         ));
              //   },
              // )
            ],
          ),
          SizedBox(
            height: 25.sp,
          ),
          Text(
            "Menu",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 30.sp),
          ),
          SizedBox(
            height: 25.sp,
          ),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.getProfile()),
            child: Container(
              color: context.theme.primaryColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Image.asset(
                            AppIcons.user,
                            color: context.theme.indicatorColor,
                            height: 20.sp,
                          ),
                          SizedBox(
                            width: 10.sp,
                          ),
                          Text(
                            "My Profile",
                            style: TextStyle(
                              fontSize: 16.sp,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                      SvgPicture.asset(
                        AppIcons.arrowRight,
                        color: context.theme.indicatorColor,
                        height: 18.sp,
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.favourites,
            onTap: () => Get.toNamed(AppRoutes.getFavourites()),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.myRides,
            onTap: () => Get.toNamed(AppRoutes.getMyRides()),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.referAndEarn,
            onTap: () => Get.toNamed(AppRoutes.refer),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.coupons,
            onTap: () => Get.toNamed(AppRoutes.coupons),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.notification,
            onTap: () => Get.toNamed(AppRoutes.getNotification()),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.setting,
            onTap: () => Get.toNamed(AppRoutes.getSettings()),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.help,
            onTap: () => Get.toNamed(AppRoutes.getUserHelp()),
          ),
          SizedBox(
            height: 30.sp,
          ),
          LeftMenuItem(
            item: leftMenuController.logOut,
            onTap: () => Get.bottomSheet(LogoutBottomSheet()),
          )
        ],
      ),
    );
  }
}

class LeftMenuItem extends StatelessWidget {
  final LeftMenuItemModel item;
  final void Function()? onTap;

  LeftMenuItem({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: context.theme.primaryColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Image.asset(
                  item.icon,
                  color: context.theme.indicatorColor,
                  height: 20.sp,
                ),
                SizedBox(
                  width: 10.sp,
                ),
                Text(
                  item.text,
                  style: TextStyle(
                    fontSize: 16.sp,
                    height: 1,
                  ),
                ),
              ],
            ),
            SvgPicture.asset(
              AppIcons.arrowRight,
              height: 18.sp,
              color: context.theme.indicatorColor,
            )
          ],
        ),
      ),
    );
  }
}

class LogoutBottomSheet extends StatelessWidget {
  const LogoutBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final LeftMenuController leftMenuController = Get.find();
    return Container(
      padding: EdgeInsets.all(24.sp),
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(8.sp),
            topRight: Radius.circular(8.sp),
          )),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(
            "Log out ?",
            style: TextStyle(
                color: context.theme.textTheme.titleLarge?.color,
                fontWeight: FontWeight.w600,
                fontSize: 20.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 5.sp,
          ),
          Text(
            "Are you sure you want to log out?",
            style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 20.sp,
          ),
          RedButton(
            text: "Logout",
            onTap: () => leftMenuController.logoutUser(),
          ),
          SizedBox(
            height: 20.sp,
          ),
          WhiteButton(
            text: "Go Back",
            onTap: () => Get.back(),
          ),
        ],
      ),
    );
  }
}
