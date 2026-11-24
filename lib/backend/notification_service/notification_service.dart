import 'dart:isolate';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/ride_cancelled_dialog.dart';
import '../../core/widgets/scheduled_booking_confirm_dialog.dart';
import '../../helper/logger.dart';

class NotificationService {
  static Future<void>? _initFuture;

  /// Starts initialization once and returns the same Future to every caller, so it can be
  /// kicked off without blocking app startup while still being awaited before first use.
  static Future<void> ensureInitialized() => _initFuture ??= _init();

  @Deprecated('Use ensureInitialized()')
  static Future<void> onInit() => ensureInitialized();

  static Future<void> _init() async {
    await AwesomeNotifications().initialize(
        null,
        [
          NotificationChannel(
            icon: "resource://drawable/notification_icon",
            channelGroupKey: "high_importance_channel",
            channelKey: "high_importance_channel",
            channelName: "Waiver user notification channel",
            channelDescription: "Notification channel for Waiver User  app",
            importance: NotificationImportance.Max,
            channelShowBadge: true,
            onlyAlertOnce: true,
            playSound: true,
            criticalAlerts: true,
          )
        ],
        channelGroups: [
          NotificationChannelGroup(
              channelGroupKey: ("high_importance_channel"),
              channelGroupName: "Waiver user notification channel"),
        ],
        debug: kDebugMode);

    // Notification permission is requested once by the splash flow (after the first frame).
    await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onActionReceivedMethod,
        onDismissActionReceivedMethod: onDismissActionReceivedMethod,
        onNotificationCreatedMethod: onNotificationCreatedMethod,
        onNotificationDisplayedMethod: onNotificationDisplayedMethod);
  }

  static Future<void> onActionReceivedMethod(ReceivedAction action) async {}

  static Future<void> onDismissActionReceivedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification notification) async {}

  static Future<void> showNotification(
      {required RemoteMessage notification, doNotShow = false}) async {
    OrderDetailsModel data = OrderDetailsModel.fromJson(notification.data);
    box.write(BoxKeys.paymentType, data.paymentType);
    if (!doNotShow)
      _showNotification(title: data.title ?? "", body: data.body ?? "");

    HomeController? homeController;
    if (Get.isRegistered<HomeController>()) {
      homeController = Get.find<HomeController>();
    }

    Interceptor.logNotificationBody(notification);

    final String rideId = data.rideId ?? "";
    if (homeController != null) {
      homeController.rideID.value = rideId;
    }

    final String rideStatus = data.rideStatus ?? "";
    switch (rideStatus) {
      case "ACD":
        if (Get.isRegistered<RideOptionsController>()) {
          Get.find<RideOptionsController>().clearSelectedFields();
        }
        Get.until((route) => route.settings.name == AppRoutes.home);
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.loading;
          await homeController.getRideDetails(rideId: rideId);
          homeController.passengerState.value = PassengerState.waitingForDriver;
        }
        break;

      case "RDP":
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.loading;
          await homeController.getRideDetails(rideId: rideId);
          await homeController.getOtp(type: "APO", rideId: rideId);
          homeController.passengerState.value = PassengerState.driverArrived;
        }
        break;

      case "ONG":
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.loading;
          await homeController.getRideDetails(rideId: rideId);
          homeController.passengerState.value =
              PassengerState.goingToDestination;
        }
        break;

      case "RDF":
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.loading;
          await homeController.getRideDetails(rideId: rideId);
          await homeController.getOtp(type: "ADO", rideId: rideId);
          homeController.passengerState.value =
              PassengerState.reachedDestination;
          homeController.polyline.value = null;
        }
        break;

      case "PID":
        if (homeController != null) {
          homeController.polyline.value = null;
          homeController.passengerState.value = PassengerState.loading;
          await homeController.getRideDetails(rideId: rideId);
          await homeController.getRidePayment(rideId);
          homeController.passengerState.value = PassengerState.makingPayment;
        }
        break;

      case "CAD":
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.idle;
          homeController.destinationLocation.value = null;
          homeController.driverPostion.value = null;
          homeController.polyline.value = null;
        }
        Get.dialog(RideCancelledDialog(isCancelledUser: false));
        break;

      case "COD":
        if (Get.isDialogOpen ?? false) Get.back();
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.idle;
          homeController.driverPostion.value = null;
          homeController.destinationLocation.value = null;
          homeController.polyline.value = null;
        }
        break;

      case "RID":
        if (homeController != null) {
          homeController.passengerState.value = PassengerState.review;
        }
        if (Get.isDialogOpen ?? false) Get.back();
        break;

      case "SCD":
        final utcTime = DateTime.tryParse(data.bookingTime.toString());
        if (utcTime != null) {
          final istTime = utcTime.add(const Duration(hours: 5, minutes: 30));
          final formattedIst =
              DateFormat("EEEE, d MMMM y 'at' hh:mm a").format(istTime);
          Get.dialog(BookingRideCard(
            id: rideId,
            dropLocation: data.endLoc ?? '',
            pickupLocation: data.startLoc ?? '',
            scheduledTime: formattedIst,
          ));
        }
        break;
      case "SOUT":
        Get.offAllNamed(AppRoutes.getLoginRoute());
        box.erase();
        AppConstants.showToast(
            message: 'Your are logged in to another device. Please Re-login',
            duration: 6);
        break;
    }
  }

  static Future<void> backgroundNotificationHandles(
      {required RemoteMessage notification}) async {
    // 1. Ensure GetStorage is ready (even though handled in main.dart handler)
    await GetStorage.init();

    // 2. Parse data
    OrderDetailsModel data = OrderDetailsModel.fromJson(notification.data);

    // 3. Persist immediately (This is the background sync)
    if (data.rideId != null) box.write(BoxKeys.rideId, data.rideId);
    if (data.paymentType != null)
      box.write(BoxKeys.paymentType, data.paymentType);

    // 4. Try to communicate with foreground
    final SendPort? sendPort =
        IsolateNameServer.lookupPortByName('main_send_port');
    if (sendPort != null) {
      sendPort.send({
        'title': data.title ?? notification.notification?.title ?? 'New Update',
        'body': data.body ?? notification.notification?.body ?? '',
        'data': notification.data,
      });
      print('notification data sent to foreground isolate');
    } else {
      // 5. Fallback: Foreground is dead, show notification directly from background isolate
      _showNotification(
        title: data.title ?? notification.notification?.title ?? 'New Update',
        body: data.body ?? notification.notification?.body ?? '',
      );
      print(
          'Foreground isolate not found. Showing notification from background isolate.');
    }
  }

  static Future<void> _showNotification(
      {required String title, required String body}) async {
    // Main isolate: wait for channel setup started at launch (no-op once done).
    // Background isolate: _initFuture is null there, so behaviour is unchanged.
    final pendingInit = _initFuture;
    if (pendingInit != null) await pendingInit;
    await AwesomeNotifications().cancel(101);
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        notificationLayout: NotificationLayout.BigPicture,
        icon: "resource://drawable/notification_icon",
        // largeIcon: "resource://drawable/notification_icon",
        id: 101,
        backgroundColor: AppColors.black,
        channelKey: "high_importance_channel",
        title: title,
        body: body,
        autoDismissible: true,
      ),
    );
  }
}
