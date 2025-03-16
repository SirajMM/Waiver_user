import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:toastification/toastification.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class AppConstants {
  static final String lightMapStyle = 'assets/map_theme/light_theme.json';
  static final String darkMapStyle = 'assets/map_theme/dark_theme.json';
  static LocationData? locationData;

  static void showToast(
      {required String message, bool isSuccess = false, int duration = 2}) {
    toastification.dismissAll(delayForAnimation: false);
    toastification.show(
      title: Text(
        message,
        style: TextStyle(color: isSuccess ? AppColors.black : AppColors.white),
      ),
      icon: Offstage(),
      showProgressBar: true,
      type: ToastificationType.info,
      // applyBlurEffect: true,
      borderSide: BorderSide(color: Colors.transparent),
      progressBarTheme: ProgressIndicatorThemeData(
          color: isSuccess ? null : Get.context!.theme.indicatorColor,
          linearMinHeight: 1),
      closeButton: ToastCloseButton(
        buttonBuilder: (context, onClose) => Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onClose,
            child: Icon(
              Icons.close,
              color: AppColors.grey122.withValues(alpha: .5),
            ),
          ),
        ),
      ),
      autoCloseDuration: Duration(seconds: duration),
      backgroundColor: isSuccess ? AppColors.yellow230 : AppColors.black,
      alignment: Alignment.bottomCenter,
      animationDuration: Duration(milliseconds: 500),
    );
  }
}

extension StringExtension on String {
  String changeDateFormat({String? fromFormat, String? toFormat}) =>
      DateFormat(toFormat ?? "yyyy-MM-dd")
          .format(DateFormat(fromFormat ?? "dd / MMM / yyyy").parse(this));
}

extension DateTimeExtensions on DateTime? {
  String changeDateFormat({String? format}) =>
      this == null ? "" : DateFormat(format ?? "yyyy-MM-dd").format(this!);
}
