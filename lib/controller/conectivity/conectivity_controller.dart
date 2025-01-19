import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NetworkController extends GetxController {
  final Connectivity _connectivity = Connectivity();

  @override
  void onInit() {
    super.onInit();

    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _updateConnectionStatus(
      List<ConnectivityResult> connectivityResult) async {
    Get.closeAllSnackbars();

    if (connectivityResult.contains(ConnectivityResult.none)) {
      _showSnackbar(
        message: 'PLEASE CONNECT TO THE INTERNET',
        backgroundColor: Colors.red[400]!,
        icon: Icons.wifi_off,
      );
    } else {
      _showSnackbar(
        message: 'CONNECTED',
        backgroundColor: Colors.green[400]!,
        icon: Icons.wifi,
        duration: const Duration(seconds: 1),
      );
    }

    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }

    final isPoorConnection = await _isPoorConnection();

    if (isPoorConnection) {
      _showSnackbar(
        message: 'POOR CONNECTION',
        backgroundColor: Colors.orange[400]!,
        icon: Icons.signal_cellular_connected_no_internet_4_bar,
      );
    }
  }

  void _showSnackbar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration duration = const Duration(days: 1),
  }) {
    Get.rawSnackbar(
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      isDismissible: false,
      duration: duration,
      backgroundColor: backgroundColor,
      icon: Icon(
        icon,
        color: Colors.white,
        size: 35,
      ),
      margin: EdgeInsets.zero,
      snackStyle: SnackStyle.GROUNDED,
    );
  }

  Future<bool> _isPoorConnection() async {
    try {
      final stopwatch = Stopwatch()..start();
      final result = await InternetAddress.lookup('google.com');
      stopwatch.stop();
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return stopwatch.elapsedMilliseconds > 1000;
      }
    } catch (e) {
      return true;
    }
    return true;
  }
}
