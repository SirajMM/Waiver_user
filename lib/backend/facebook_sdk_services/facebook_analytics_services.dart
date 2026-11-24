import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/widgets.dart';

class FacebookAnalyticsService {
  static final FacebookAppEvents facebookAppEvents = FacebookAppEvents();

  static Future<void> initialize() async {
    if (Platform.isIOS) {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        // iOS only shows the ATT prompt while the app is fully active. Right after another
        // system dialog (notifications/location at startup) the app is briefly inactive,
        // and iOS then skips the prompt silently. Wait for active, then let it settle.
        await _waitUntilAppActive();
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    }
  }

  static Future<void> _waitUntilAppActive(
      {Duration timeout = const Duration(seconds: 30)}) async {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      return;
    }
    final resumed = Completer<void>();
    final listener = AppLifecycleListener(onResume: () {
      if (!resumed.isCompleted) resumed.complete();
    });
    try {
      await resumed.future.timeout(timeout);
    } on TimeoutException {
      // Still try; worst case iOS skips the prompt, exactly as before.
    } finally {
      listener.dispose();
    }
  }

  static Future<void> logAppLaunch() async {
    await facebookAppEvents.logEvent(name: 'app_launch');
    print('Logged app launch event');
  }

  /// Startup entry point. Must run after the first frame and after the other system
  /// permission prompts: iOS silently ignores the tracking (ATT) prompt if another system
  /// dialog is showing or the app has no UI yet. Never throws, so startup can't fail here.
  static Future<void> initAndLogLaunch() async {
    try {
      await initialize();
      await logAppLaunch();
    } catch (e) {
      print('Facebook analytics init failed: $e');
    }
  }

  static Future<void> logCustomEvent(String eventName,
      {Map<String, dynamic>? parameters}) async {
    await facebookAppEvents.logEvent(
      name: eventName,
      parameters: parameters,
    );
    print('Logged custom event: $eventName');
  }

  static Future<void> logPurchase({
    required double amount,
    required String currency,
    Map<String, dynamic>? parameters,
  }) async {
    await facebookAppEvents.logPurchase(
      amount: amount,
      currency: currency,
      parameters: parameters,
    );
    print('Logged purchase event: $amount $currency');
  }

  static Future<void> setUserData({
    String? email,
    String? phone,
    String? userId,
  }) async {
    await facebookAppEvents.setUserData(
      email: email ?? '',
      phone: phone ?? '',
    );
    print('Set user data for Facebook');
  }
}
