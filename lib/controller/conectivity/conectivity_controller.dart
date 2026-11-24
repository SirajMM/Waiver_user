import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:location/location.dart';

class NetworkController extends GetxService {
  final InternetConnectionChecker connectionChecker =
      InternetConnectionChecker.instance;
  late final StreamSubscription<InternetConnectionStatus> subscription;
  String? _currentMessage;
  bool _isFirstCheck = true;

  final InternetConnectionChecker customChecker =
      InternetConnectionChecker.createInstance(
    slowConnectionConfig: SlowConnectionConfig(
      enableToCheckForSlowConnection: true,
      slowConnectionThreshold: const Duration(seconds: 4),
    ),
  );
  @override
  void onInit() {
    super.onInit();
    subscription =
        connectionChecker.onStatusChange.listen(_updateConnectionStatus);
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
    if (_isFirstCheck) {
      _isFirstCheck = false;
      if (status == InternetConnectionStatus.connected) return;
    }
    if (status == InternetConnectionStatus.disconnected) {
      _showSnackbar(
        message: 'PLEASE CONNECT TO THE INTERNET',
        backgroundColor: Colors.red[400]!,
        icon: Icons.wifi_off,
      );
    } else if (status == InternetConnectionStatus.connected) {
      _showSnackbar(
        message: 'CONNECTED',
        backgroundColor: Colors.green[400]!,
        icon: Icons.wifi,
        duration: const Duration(seconds: 1),
      );
    } else {
      if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    }
    bool isPoorConnection = await _isPoorConnection();
    if (isPoorConnection) {
      _showSnackbar(
        message: 'LOW NETWORK SPEED',
        backgroundColor: Colors.orange[400]!,
        icon: Icons.signal_cellular_connected_no_internet_4_bar,
      );
    } else {
      if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    }
  }

  void _showSnackbar({
    required String message,
    required Color backgroundColor,
    required IconData icon,
    Duration duration = const Duration(days: 1),
  }) {
    if (_currentMessage == message) return;
    _currentMessage = message;
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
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

  bool _requestingService = false;

  /// Asks once to turn GPS back on each time it is switched off. Previously this retried
  /// recursively; where the system dialog can't be shown (some OEM ROMs) requestService()
  /// returns false instantly, turning that into a tight endless loop of platform calls.
  Future<void> _requestPermission(ServiceStatus status) async {
    if (status != ServiceStatus.disabled || _requestingService) return;
    _requestingService = true;
    try {
      await Location().requestService();
    } catch (_) {
      // Ignore: the Location screen / home recenter handle GPS being off.
    } finally {
      _requestingService = false;
    }
  }
}
