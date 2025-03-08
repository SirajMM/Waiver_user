import 'dart:developer';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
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

  static Future<void> onDismissActionReceivedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification notification) async {}

  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification notification) async {}

  static Future<void> showNotification(
      {required RemoteMessage notification}) async {
    _showNotification(notification: notification);

    HomeController homeController = Get.find<HomeController>();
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

  static Future<void> backgroundNotificationHandles(
      {required RemoteMessage notification}) async {
    final SendPort? sendPort =
        IsolateNameServer.lookupPortByName('main_send_port');
    if (sendPort != null) {
      sendPort.send({
        'title': notification.notification?.title ?? '',
        'body': notification.notification?.body ?? '',
        'data': notification.data,
      });
      print('notification data :${notification.data} ');
    }
  }

  static Future<void> _showNotification(
      {required RemoteMessage notification}) async {
    await AwesomeNotifications().cancelAll();
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        notificationLayout: NotificationLayout.BigPicture,
        // icon: "assets/icons/app_icon.png",
        // id: math.Random().nextInt(100000000),
        id: 101,
        backgroundColor: AppColors.black,
        channelKey: "high_importance_channel",
        title: notification.notification?.title ?? "",
        body: notification.notification?.body ?? "",
        autoDismissible: true,
      ),
    );
  }
}
