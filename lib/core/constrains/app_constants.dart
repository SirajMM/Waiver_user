import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:toastification/toastification.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

import '../../helper/router.dart';
import '../../main.dart';

class AppConstants {
  static final String lightMapStyle = 'assets/map_theme/light_theme.json';
  static final String darkMapStyle = 'assets/map_theme/dark_theme.json';
  static LocationData? locationData;

  static void showToast({required String message, bool isSuccess = false, int duration = 2}) {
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
          color: isSuccess ? null : Get.context!.theme.tabBarTheme.indicatorColor, linearMinHeight: 1),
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

  static void handleError(Object e, {StackTrace? s}) {
    log('Error: $e', error: e, stackTrace: s);
    String errorMessage;
    if (e is SocketException) {
      errorMessage = 'Network error: ${e.message}';
    } else if (e is HttpException) {
      try {
        final error = jsonDecode(e.message);
        if (error['code'] == "authentication_failed") {
          Get.deleteAll(force: true);
          Get.offAllNamed(AppRoutes.getLoginRoute());
          box.erase();
          return AppConstants.showToast(
              message: 'You\'r session has expired. Please Re-login', duration: 8);
        } else if (error['code'] == "user_not_found") {
          Get.deleteAll(force: true);
          Get.offAllNamed(AppRoutes.getLoginRoute());
          box.erase();
          return AppConstants.showToast(
              message: 'User not found. Please Re-login with valid phone number', duration: 8);
        }

        errorMessage = extractErrorMessage(error);
      } catch (_) {
        errorMessage = 'Something went wrong';
      }
    } else if (e is TimeoutException) {
      errorMessage = 'Request timed out. Please try again.';
    } else if (e is ClientException) {
      errorMessage = 'Connection failed: ${e.message}';
    } else if (e is FormatException) {
      errorMessage = e.message;
    } else if (e is RangeError) {
      errorMessage = "Oops! Something went wrong.";
    } else if (e is Exception) {
      String fullError = e.toString();
      errorMessage =
          fullError.startsWith('Exception: ') ? fullError.substring('Exception: '.length) : fullError;
    } else if (e is Error) {
      errorMessage = e.toString();
    } else {
      errorMessage = e.toString();
    }

    if (errorMessage.isEmpty ||
        errorMessage == 'Exception' ||
        errorMessage == e.runtimeType.toString()) {
      errorMessage = 'An unexpected error occurred. Please try again.';
    }

    AppConstants.showToast(message: errorMessage);
  }

  static String extractErrorMessage(dynamic error) {
    final msg = error['message'];

    if (msg is List && msg.isNotEmpty) {
      return msg.first.toString();
    }

    if (msg is String) {
      return msg;
    }

    return 'Something went wrong';
  }

  static String formatSecondsToHrAndMin(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    // int seconds = totalSeconds % 60;

    return '${hours}h ${minutes}m';
  }
}

extension StringExtension on String {
  String changeDateFormat({String? fromFormat, String? toFormat}) => DateFormat(toFormat ?? "yyyy-MM-dd")
      .format(DateFormat(fromFormat ?? "dd / MMM / yyyy").parse(this));
}

extension DateTimeExtensions on DateTime? {
  String changeDateFormat({String? format}) =>
      this == null ? "" : DateFormat(format ?? "yyyy-MM-dd").format(this!);
}
