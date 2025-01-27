import 'dart:developer';
import 'dart:math' as math;

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

class NotificationService {
  static Future<void> onInit() async {
    await AwesomeNotifications().initialize(
        null,
        [
          NotificationChannel(
            channelKey: "basic_notification_channel",
            channelName: "Waiver Driver notification channel",
            channelDescription:
                "Notification channel for Waiver Driver man app",
            importance: NotificationImportance.Max,
            channelShowBadge: true,
            onlyAlertOnce: true,
            playSound: true,
            criticalAlerts: true,
          )
        ],
        channelGroups: [
          NotificationChannelGroup(
              channelGroupKey: ("basic_notification_channels"),
              channelGroupName: "Waiver Driver notification channel"),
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

  static Future<void> onDismissActionReceivedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification notification) async {}

  static Future<void> showNotification(
      {required RemoteMessage notification}) async {
    _showNotification(notification: notification);
    HomeController homeController = Get.put(HomeController(parser: Get.find()));
    log("notification.data");
    print(notification.data);
    OrderDetailsModel data = OrderDetailsModel.fromJson(notification.data);
    box.write(BoxKeys.paymentType, data.paymentType);
    print(data.rideStatus);

    if (data.rideStatus == "ACD") {
      Get.until((route) => route.settings.name == AppRoutes.home);
      homeController.passengerState.value = PassengerState.loading;
      await homeController.getRideDetails(rideId: data.rideId ?? "");
      homeController.passengerState.value = PassengerState.waitingForDriver;
    } else if (data.rideStatus == "RDP") {
      homeController.passengerState.value = PassengerState.loading;
      await homeController.getRideDetails(rideId: data.rideId ?? "");
      await homeController.getOtp(type: "APO", rideId: data.rideId ?? "");
      homeController.passengerState.value = PassengerState.driverArrived;
      homeController.driverPostion.value = null;
    } else if (data.rideStatus == "ONG") {
      homeController.passengerState.value = PassengerState.loading;
      await homeController.getRideDetails(rideId: data.rideId ?? "");
      homeController.passengerState.value = PassengerState.goingToDestination;
    } else if (data.rideStatus == "RDF") {
      homeController.passengerState.value = PassengerState.loading;
      await homeController.getRideDetails(rideId: data.rideId ?? "");
      await homeController.getOtp(type: "ADO", rideId: data.rideId ?? "");
      homeController.passengerState.value = PassengerState.reachedDestination;
    } else if (data.rideStatus == "PID") {
      print("notification Pid");
      homeController.passengerState.value = PassengerState.loading;
      await homeController.getRideDetails(rideId: data.rideId ?? "");
      await homeController.getRidePayment(data.rideId ?? "");
      homeController.passengerState.value = PassengerState.makingPayment;
      print("notification Pid screen");
    } else if (data.rideStatus == "CAD") {
      homeController.passengerState.value = PassengerState.idle;
      Get.defaultDialog(
          middleText:
              "Your driver has decided to cancel or end trip, Please contact customer support if necessary");
    } else if (data.rideStatus == "COD") {
      homeController.passengerState.value = PassengerState.idle;
      // Get.defaultDialog(
      //     middleText:
      //     "Your driver has decided to cancel or end trip, Please contact customer support if necessary");
    }
  }

  static Future<void> _showNotification(
      {required RemoteMessage notification}) async {
    AwesomeNotifications().createNotification(
      content: NotificationContent(
          notificationLayout: NotificationLayout.BigPicture,
          // icon: "assets/icons/app_icon.png",
          id: math.Random().nextInt(100000000),
          backgroundColor: AppColors.white,
          channelKey: "basic_notification_channel",
          title: notification.notification?.title ?? "",
          body: notification.notification?.body ?? "",
          autoDismissible: true),
    );
  }
}
