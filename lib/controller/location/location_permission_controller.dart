import 'dart:developer';

import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart' as p_handler;
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

/// True when the app may use location. On iOS 14+ a user who turns off "Precise Location"
/// gets [PermissionStatus.grantedLimited] (approximate). That still works for the app, and
/// treating it as "not granted" would trap them on the Location screen: re-requesting shows
/// no dialog for an already-answered permission.
bool isLocationPermissionGranted(PermissionStatus status) =>
    status == PermissionStatus.granted ||
    status == PermissionStatus.grantedLimited;

/// Where to go once location is available: home if logged in, otherwise sign-in.
String routeAfterLocationReady() {
  final token = box.read(BoxKeys.token);
  return (token?.isEmpty ?? true)
      ? AppRoutes.getSignInRoute()
      : AppRoutes.getHome();
}

/// Drives the "Location not enabled" screen.
///
/// Separate from the splash controller on purpose: sharing one controller type between two
/// routes re-ran the whole splash flow and let the splash route's disposal delete the
/// instance this screen still used.
class LocationPermissionController extends GetxController {
  /// A permission/GPS request is in progress (its system dialogs also trigger app resume).
  bool _busy = false;

  /// Navigation already started; ignore any further taps or resume events.
  bool _navigated = false;

  /// "Allow Permission" button.
  Future<void> requestLocPermission() async {
    if (_busy || _navigated) return;
    _busy = true;
    try {
      final location = Location();
      if (!await location.serviceEnabled()) {
        // Android: shows the system "turn on location" dialog.
        // iOS: apps can't enable it; the plugin shows a "go to Settings" alert and returns
        // false. When the user comes back from Settings, onAppResumed() moves on.
        if (!await location.requestService()) return;
      }

      var permission = await location.hasPermission();
      if (permission == PermissionStatus.denied) {
        permission = await location.requestPermission();
      }
      if (permission == PermissionStatus.deniedForever) {
        final opened = await p_handler.openAppSettings();
        if (!opened) log("Could not open app settings.");
      }

      if (isLocationPermissionGranted(permission)) _goNext();
    } catch (e, s) {
      log('Location permission request failed', error: e, stackTrace: s);
    } finally {
      _busy = false;
    }
  }

  /// App came back to the foreground, e.g. from Settings. Moves on once location is usable.
  /// Skipped while a request is running: that request navigates itself when it completes.
  Future<void> onAppResumed() async {
    if (_busy || _navigated) return;
    try {
      final location = Location();
      final (permission, serviceOn) =
          await (location.hasPermission(), location.serviceEnabled()).wait;
      if (_busy || _navigated) return; // state may have changed while awaiting
      if (isLocationPermissionGranted(permission) && serviceOn) _goNext();
    } catch (e, s) {
      log('Location status check failed', error: e, stackTrace: s);
    }
  }

  void _goNext() {
    if (_navigated) return;
    _navigated = true;
    Get.offAllNamed(routeAfterLocationReady());
  }
}
