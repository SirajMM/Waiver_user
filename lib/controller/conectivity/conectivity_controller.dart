import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:location/location.dart';

class NetworkController extends GetxService {
  final InternetConnectionChecker connectionChecker = InternetConnectionChecker.instance;
  late final StreamSubscription<InternetConnectionStatus> subscription;

  final InternetConnectionChecker customChecker = InternetConnectionChecker.createInstance(
    slowConnectionConfig: SlowConnectionConfig(
      enableToCheckForSlowConnection: true,
      slowConnectionThreshold: const Duration(seconds: 4),
    ),
  );
  @override
  void onInit() async {
    super.onInit();
    subscription = connectionChecker.onStatusChange.listen(_updateConnectionStatus);
    Geolocator.getServiceStatusStream().listen(_requestPermission);
  }

  @override
  void onClose() {
    subscription.cancel();
    customChecker.dispose();
    connectionChecker.dispose();
    super.onClose();
  }

  Future<void> _updateConnectionStatus(InternetConnectionStatus status) async {
    if (status == InternetConnectionStatus.disconnected) {
      if (Get.isSnackbarOpen) Get.back();
      _showSnackbar(
        message: 'PLEASE CONNECT TO THE INTERNET',
        backgroundColor: Colors.red[400]!,
        icon: Icons.wifi_off,
      );
    } else {
      if (Get.isSnackbarOpen) Get.back();
      _showSnackbar(
        message: 'CONNECTED',
        backgroundColor: Colors.green[400]!,
        icon: Icons.wifi,
        duration: const Duration(seconds: 1),
      );
    }
    if (Get.isSnackbarOpen) Get.back();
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
      bool isConnected = await customChecker.hasConnection;
      return !isConnected;
    } catch (e) {
      return true;
    }
  }

  Future<void> _requestPermission(ServiceStatus status) async {
    if (status == ServiceStatus.disabled) {
      bool isEnabled = await Location().requestService();
      if (!isEnabled) _requestPermission(status);
    }
  }
}
