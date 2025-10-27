import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/settings/settings_model.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

import '../../backend/parser/settings/settings_parser.dart';
import '../../core/theme/app_theme.dart';

class SettingController extends GetxController {
  final SettingsParser parser;
  SettingController({required this.parser});
  @override
  void onInit() {
    super.onInit();
    loadAppVersion();
  }

  RxString appVersion = ''.obs;

  SettingItemModel preferencesItem =
      SettingItemModel(header: "Preferences", text: "Manage preferences", icon: AppIcons.preferences);

  SettingItemModel logoutItem =
      SettingItemModel(header: "Logout", text: "Logout your account", icon: AppIcons.logout);
  SettingItemModel deleteAccountItem =
      SettingItemModel(header: "Delete Account", text: "Delete all your data", icon: AppIcons.delete);

  Future<void> deleteAccount() async {
    try {
      var response = await ApiServices.deleteAccount(body: {});
      if (response.status == 200) {
        AppConstants.showToast(message: "Your Account deleted.", isSuccess: true);
        await box.erase();
        Get.changeTheme(AppTheme.lightTheme);
        Get.changeThemeMode(ThemeMode.light);
        await Get.deleteAll(force: true);
        Get.offAllNamed(AppRoutes.login);
      } else {
        AppConstants.showToast(message: response.message ?? "Oops something went wrong");
      }
    } catch (error) {
      AppConstants.handleError(error);
    }
  }

  Future<void> deleteUser() async {
    await Get.showOverlay(
        loadingWidget: LoadingBarsAnimation(), asyncFunction: () async => deleteAccount());
  }

  Future<void> loadAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    appVersion.value = 'Version ${packageInfo.version}';
  }
}
