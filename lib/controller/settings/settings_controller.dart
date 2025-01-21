import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/settings/settings_model.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/theme/app_theme.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/snackbar.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

import '../../backend/parser/settings/settings_parser.dart';

class SettingController extends GetxController {
  final SettingsParser parser;
  SettingController({required this.parser});

  SettingItemModel preferencesItem = SettingItemModel(
      header: "Preferences",
      text: "Manage preferences",
      icon: AppIcons.preferences);
  SettingItemModel darkModeItem = SettingItemModel(
      header: "Dark Mode", text: "Switch dark mode", icon: AppIcons.darkMode);
  SettingItemModel logoutItem = SettingItemModel(
      header: "Logout", text: "Logout your account", icon: AppIcons.logout);
  SettingItemModel deleteAccountItem = SettingItemModel(
      header: "Delete Account",
      text: "Delete all your data",
      icon: AppIcons.delete);

  void changeDarkMode() {
    Get.back();
    Get.changeTheme(box.read(BoxKeys.darkMode) == "1"
        ? AppTheme.lightTheme
        : AppTheme.darkTheme);

    if (box.read(BoxKeys.darkMode) == "1") {
      box.write(BoxKeys.darkMode, "0");
    } else {
      box.write(BoxKeys.darkMode, "1");
    }

    Get.offAllNamed(AppRoutes.home);
  }

  void logoutUser() {
    Get.showOverlay(
        loadingWidget: LoadingBarsAnimation(),
        asyncFunction: () async => logout());
  }

  Future<void> logout() async {
    try {
      var response = await ApiServices.logout(body: {});
      if (response.status == 200) {
        await box.erase();
        Get.offAllNamed(AppRoutes.login);
      } else {
        AppConstants.showToast(message: response.message ?? "");
      }
    } catch (error) {
      AppConstants.showToast(message: "OOPS Something went wrong");
    }
  }

  Future<void> deleteAccount() async {
    try {
      var response = await ApiServices.deleteAccount(body: {});
      if (response.status == 200) {
        await box.erase();
        Get.offAndToNamed(AppRoutes.login);
      } else {
        Get.showSnackbar(GetSnackBar(
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.transparent,
            padding: EdgeInsets.zero,
            messageText: AppSnackBar(text: response.message ?? "")));
      }
    } catch (error) {
      AppConstants.showToast(message: "OOPS Something went wrong");
    }
  }

  void deleteUser() {
    Get.showOverlay(
        loadingWidget: LoadingBarsAnimation(),
        asyncFunction: () async => deleteAccount());
  }
}
