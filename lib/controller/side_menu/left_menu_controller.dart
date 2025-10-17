import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/side_menu/left_menu_model.dart';
import 'package:waiver_user/backend/parser/side_menu/side_menu_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/theme/app_theme.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class LeftMenuController extends GetxController implements GetxService {
  final SideMenuParser parser;
  LeftMenuController({required this.parser});

  LeftMenuItemModel myProfile = LeftMenuItemModel(icon: AppIcons.user, text: 'My Profile');
  LeftMenuItemModel favourites = LeftMenuItemModel(icon: AppIcons.favouritesIcon, text: 'Favourites');

  LeftMenuItemModel myRides = LeftMenuItemModel(icon: AppIcons.clockIcon, text: 'My Rides');
  LeftMenuItemModel referAndEarn =
      LeftMenuItemModel(icon: AppIcons.referAndEarn, text: 'Refer And Earn');
  LeftMenuItemModel coupons = LeftMenuItemModel(icon: AppIcons.couponIcon, text: 'My Coupons');
  LeftMenuItemModel notification = LeftMenuItemModel(icon: AppIcons.notification, text: 'Notification');
  LeftMenuItemModel setting = LeftMenuItemModel(icon: AppIcons.setting, text: 'Settings');
  LeftMenuItemModel help = LeftMenuItemModel(icon: AppIcons.help, text: 'Help');
  LeftMenuItemModel logOut = LeftMenuItemModel(icon: AppIcons.logout, text: 'Logout');

  void logoutUser() {
    Get.showOverlay(
      loadingWidget: LoadingBarsAnimation(),
      asyncFunction: () => logout(),
    );
  }

  Future<void> logout() async {
    try {
      var response = await ApiServices.logout(body: {});

      if (response.status == 200) {
        await box.erase();
        Get.changeTheme(AppTheme.lightTheme);
        Get.changeThemeMode(ThemeMode.light);
        await Get.deleteAll(force: true);
      }
    } catch (error) {
      AppConstants.handleError(error);
    } finally {
      Get.offAllNamed(AppRoutes.getLoginRoute());
    }
  }

  Future<void> changeDarkMode() async {
    final HomeController homeController = Get.find<HomeController>();

    final isDarkMode = box.read(BoxKeys.darkMode) == "1";
    log("is_dark_mode : $isDarkMode");

    final GoogleMapController controller = await homeController.googleMapController.future;

    if (isDarkMode) {
      final lightStyle = await rootBundle.loadString(AppConstants.lightMapStyle);
      await controller.setMapStyle(lightStyle);

      Get.changeTheme(AppTheme.lightTheme);
      Get.changeThemeMode(ThemeMode.light);

      box.write(BoxKeys.darkMode, "0");
    } else {
      final darkStyle = await rootBundle.loadString(AppConstants.darkMapStyle);
      await controller.setMapStyle(darkStyle);

      Get.changeTheme(AppTheme.darkTheme);
      Get.changeThemeMode(ThemeMode.dark);

      box.write(BoxKeys.darkMode, "1");
    }

    Get.forceAppUpdate();
  }
}
