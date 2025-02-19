import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:waiver_user/core/widgets/snackbar.dart';

class AppConstants {
  static final String lightMapStyle = 'assets/map_theme/light_theme.json';
  static final String darkMapStyle = 'assets/map_theme/dark_theme.json';
  static LocationData? locationData;
  static showToast({required String message, int? duration}) {
    return Get.showSnackbar(GetSnackBar(
        duration: Duration(seconds: duration ?? 5),
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        messageText: AppSnackBar(text: message)));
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
