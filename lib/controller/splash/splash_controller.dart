import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart' as p_handler;
import 'package:waiver_user/backend/facebook_sdk_services/facebook_analytics_services.dart';
import 'package:waiver_user/controller/location/location_permission_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

/// Cold-start flow, run once after the splash screen's first frame:
///   notification permission -> location permission -> GPS -> analytics -> route.
///
/// Every platform call has a timeout so no OEM quirk can leave the app stuck on the
/// splash. If something times out or fails we go to the Location screen, which re-checks
/// the real status, lets the user retry, and moves on by itself once location works.
class SplashController extends GetxController {
  /// Shortest time the splash stays up (runs in parallel with the startup work).
  static const _minSplashDuration = Duration(milliseconds: 500);

  /// Status checks normally answer in milliseconds.
  static const _checkTimeout = Duration(seconds: 5);

  /// Time a user may take on a system dialog before we stop waiting for it.
  static const _dialogTimeout = Duration(seconds: 60);

  bool _started = false;

  @override
  void onReady() {
    super.onReady();
    // onReady = after the first frame, so system dialogs appear over the rendered splash.
    if (_started) return;
    _started = true;
    _runStartup();
  }

  Future<void> _runStartup() async {
    final minSplash = Future<void>.delayed(_minSplashDuration);

    // Last known position from storage (sync) so the home map opens near the user.
    AppConstants.locationData = _readLastLocation();
    log('Token: ${box.read(BoxKeys.token) ?? "No Token"}');

    String route;
    try {
      // Sequential on purpose: two permission dialogs at once can lose one result.
      await _requestNotificationPermission();
      final locationReady = await _ensureLocationReady();
      // After the other prompts: iOS drops the tracking prompt if another one is showing.
      unawaited(FacebookAnalyticsService.initAndLogLaunch());
      route =
          locationReady ? routeAfterLocationReady() : AppRoutes.getLocation();
    } catch (e, s) {
      log('Startup flow failed', error: e, stackTrace: s);
      route = AppRoutes.getLocation();
    }

    await minSplash;
    if (Get.currentRoute != route) {
      log('Navigating to: $route');
      Get.offAllNamed(route);
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      if (Platform.isIOS) {
        await FirebaseMessaging.instance
            .requestPermission(alert: true, badge: true, sound: true)
            .timeout(_dialogTimeout);
      } else if (await p_handler.Permission.notification.isDenied
          .timeout(_checkTimeout)) {
        await p_handler.Permission.notification
            .request()
            .timeout(_dialogTimeout);
      }
    } catch (e) {
      // Includes TimeoutException. Notifications are optional; never block startup on them.
      log('Notification permission step skipped: $e');
    }
  }

  /// Requests location permission, then GPS. Returns true only if both are available.
  Future<bool> _ensureLocationReady() async {
    final location = Location();
    try {
      var permission = await location.hasPermission().timeout(_checkTimeout);
      if (permission == PermissionStatus.denied) {
        permission = await location.requestPermission().timeout(_dialogTimeout);
      }

      var serviceOn = await location.serviceEnabled().timeout(_checkTimeout);
      if (!serviceOn) {
        // Android: system "turn on location" dialog. iOS: apps can't turn it on; the plugin
        // shows a "go to Settings" alert and returns false right away. Either way a "no"
        // goes to the Location screen (previously the app closed: exit(0) on iOS).
        serviceOn = await location.requestService().timeout(_dialogTimeout);
      }

      log('Permission: $permission, Service Enabled: $serviceOn');
      return isLocationPermissionGranted(permission) && serviceOn;
    } catch (e) {
      log('Location step incomplete: $e');
      return false;
    }
  }

  LocationData? _readLastLocation() {
    final data = box.read(BoxKeys.lastLocation);
    if (data == null) return null;
    return LocationData.fromMap({
      'latitude': data['latitude'],
      'longitude': data['longitude'],
      'accuracy': data['accuracy'],
      'altitude': data['altitude'],
      'speed': data['speed'],
      'speedAccuracy': data['speedAccuracy'],
      'heading': data['heading'],
      'time': data['time'],
    });
  }
}
