import 'dart:isolate';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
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
  static Future<void> onInit() async {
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
        debug: true);

    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
    await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onActionReceivedMethod,
        onDismissActionReceivedMethod: onDismissActionReceivedMethod,
        onNotificationCreatedMethod: onNotificationCreatedMethod,
        onNotificationDisplayedMethod: onNotificationDisplayedMethod);
  }

  static Future<void> onActionReceivedMethod(ReceivedAction action) async {}

  static Future<void> onDismissActionReceivedMethod(ReceivedNotification notification) async {}

  static Future<void> onNotificationCreatedMethod(ReceivedNotification notification) async {}

  static Future<void> onNotificationDisplayedMethod(ReceivedNotification notification) async {}

  static Future<void> showNotification({required RemoteMessage notification, doNotShow = false}) async {
    OrderDetailsModel data = OrderDetailsModel.fromJson(notification.data);
    box.write(BoxKeys.paymentType, data.paymentType);
    if (!doNotShow) _showNotification(title: data.title ?? "", body: data.body ?? "");

    HomeController homeController = Get.find<HomeController>();

    Interceptor.logNotificationBody(notification);

    final String rideId = data.rideId ?? "";
    homeController.rideID.value = rideId;
    final String rideStatus = data.rideStatus ?? "";
    switch (rideStatus) {
      case "ACD":
        Get.find<RideOptionsController>().clearSelectedFields();
        Get.until((route) => route.settings.name == AppRoutes.home);
        homeController.passengerState.value = PassengerState.loading;
        await homeController.getRideDetails(rideId: rideId);
        homeController.passengerState.value = PassengerState.waitingForDriver;
        break;

      case "RDP":
        homeController.passengerState.value = PassengerState.loading;
        await homeController.getRideDetails(rideId: rideId);
        await homeController.getOtp(type: "APO", rideId: rideId);
        homeController.passengerState.value = PassengerState.driverArrived;
        // homeController.driverPostion.value = null;
        break;

      case "ONG":
        homeController.passengerState.value = PassengerState.loading;
        await homeController.getRideDetails(rideId: rideId);
        homeController.passengerState.value = PassengerState.goingToDestination;
        break;

      case "RDF":
        homeController.passengerState.value = PassengerState.loading;
        await homeController.getRideDetails(rideId: rideId);
        await homeController.getOtp(type: "ADO", rideId: rideId);
        homeController.passengerState.value = PassengerState.reachedDestination;
        homeController.polyline.value = null;
        break;

      case "PID":
        homeController.polyline.value = null;
        homeController.passengerState.value = PassengerState.loading;
        await homeController.getRideDetails(rideId: rideId);
        await homeController.getRidePayment(rideId);
        homeController.passengerState.value = PassengerState.makingPayment;
        break;

      case "CAD":
        homeController.passengerState.value = PassengerState.idle;
        homeController.destinationLocation.value = null;
        homeController.driverPostion.value = null;
        homeController.polyline.value = null;
        Get.dialog(RideCancelledDialog(isCancelledUser: false));
        break;

      case "COD":
        if (Get.isDialogOpen ?? false) Get.back();
        homeController.passengerState.value = PassengerState.idle;
        homeController.driverPostion.value = null;
        homeController.destinationLocation.value = null;
        homeController.polyline.value = null;
        break;

      case "RID":
        homeController.passengerState.value = PassengerState.review;
        if (Get.isDialogOpen ?? false) Get.back();
        break;

      case "SCD":
        final utcTime = DateTime.tryParse(data.bookingTime.toString());
        if (utcTime != null) {
          final istTime = utcTime.add(const Duration(hours: 5, minutes: 30));
          final formattedIst = DateFormat("EEEE, d MMMM y 'at' hh:mm a").format(istTime);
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
            message: 'Your are logged in to another device. Please Re-login', duration: 6);
        break;
    }
  }

  static Future<void> backgroundNotificationHandles({required RemoteMessage notification}) async {
    final SendPort? sendPort = IsolateNameServer.lookupPortByName('main_send_port');
    if (sendPort != null) {
      sendPort.send({
        'title': notification.data['title'] ?? '',
        'body': notification.data['body'] ?? '',
        'data': notification.data,
      });
      print('notification data :${notification.data} ');
    }
  }

  static Future<void> _showNotification({required String title, required String body}) async {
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
