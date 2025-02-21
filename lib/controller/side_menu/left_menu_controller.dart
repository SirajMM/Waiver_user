import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/side_menu/left_menu_model.dart';
import 'package:waiver_user/backend/parser/side_menu/side_menu_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/theme/app_theme.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/snackbar.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class LeftMenuController extends GetxController implements GetxService {
  final SideMenuParser parser;
  LeftMenuController({required this.parser});

  LeftMenuItemModel myProfile =
      LeftMenuItemModel(icon: AppIcons.user, text: 'MY Profile');
  LeftMenuItemModel favourites =
      LeftMenuItemModel(icon: AppIcons.favouritesIcon, text: 'Favourites');
  LeftMenuItemModel subscription =
      LeftMenuItemModel(icon: AppIcons.subscriptionIcon, text: 'Subscription');
  LeftMenuItemModel myRides =
      LeftMenuItemModel(icon: AppIcons.clockIcon, text: 'My Rides');
  LeftMenuItemModel referAndEarn =
      LeftMenuItemModel(icon: AppIcons.referAndEarn, text: 'Refer And Earn');
  LeftMenuItemModel coupons =
      LeftMenuItemModel(icon: AppIcons.couponIcon, text: 'My Coupons');
  LeftMenuItemModel notification =
      LeftMenuItemModel(icon: AppIcons.notification, text: 'Notification');
  LeftMenuItemModel setting =
      LeftMenuItemModel(icon: AppIcons.setting, text: 'Settings');
  LeftMenuItemModel help = LeftMenuItemModel(icon: AppIcons.help, text: 'Help');
  LeftMenuItemModel logOut =
      LeftMenuItemModel(icon: AppIcons.logout, text: 'Logout');

  logoutUser() {
    Get.showOverlay(
        loadingWidget: LoadingBarsAnimation(),
        asyncFunction: () async => logout());
  }

  Future<void> logout() async {
    try {
      var response = await ApiServices.logout(body: {});

      if (response.status == 200) {
        await box.erase();
        Get.offAllNamed(AppRoutes.getLoginRoute());
      } else {
        Get.showSnackbar(GetSnackBar(
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.transparent,
            padding: EdgeInsets.zero,
            messageText: AppSnackBar(text: response.message ?? "")));
      }
    } catch (error) {
      Get.showSnackbar(const GetSnackBar(
          duration: Duration(seconds: 5),
          backgroundColor: Colors.transparent,
          padding: EdgeInsets.zero,
          messageText: AppSnackBar(text: "OOPS Something went wrong")));
    }
  }

  void changeDarkMode() async {
    final HomeController homeController = Get.find<HomeController>();

    final isDarkMode = box.read(BoxKeys.darkMode) == "1";
    log("is_dark_mode : $isDarkMode");
    if (isDarkMode) {
      homeController.googleMapController!
          .setMapStyle(await rootBundle.loadString(AppConstants.lightMapStyle));
      Get.changeTheme(AppTheme.lightTheme);
      Get.changeThemeMode(ThemeMode.light);
    } else {
      homeController.googleMapController!
          .setMapStyle(await rootBundle.loadString(AppConstants.darkMapStyle));
      Get.changeTheme(AppTheme.darkTheme);
      Get.changeThemeMode(ThemeMode.dark);
    }

    box.write(BoxKeys.darkMode, isDarkMode ? "0" : "1");
    //
    // Get.forceAppUpdate();
    update();
  }
}
