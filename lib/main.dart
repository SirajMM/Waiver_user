import 'dart:developer';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:toastification/toastification.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'backend/notification_service/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'helper/init.dart';
import 'helper/router.dart';

@pragma('vm:entry-point')
ReceivePort? _receivePort;
@pragma('vm:entry-point')
void startReceivePort() {
  IsolateNameServer.removePortNameMapping('main_send_port');
  _receivePort ??= ReceivePort();
  IsolateNameServer.registerPortWithName(_receivePort!.sendPort, 'main_send_port');

  _receivePort!.listen((message) async {
    if (message is Map<String, dynamic>) {
      print('Received message: ${message['title']}');

      try {
        RemoteMessage remoteMessage = RemoteMessage(
          data: message['data'],
          notification: RemoteNotification(
            title: message['title'] ?? '',
            body: message['body'] ?? '',
          ),
        );
        NotificationService.showNotification(notification: remoteMessage);
      } catch (e) {
        log('Error processing message: $e');
      }
    }
  });
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  NotificationService.backgroundNotificationHandles(notification: message);
  log("Handling a background message");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  await Firebase.initializeApp(
    name: "client",
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await requestPermissions();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  startReceivePort();
  await NotificationService.onInit();
  FirebaseMessaging.onMessage.listen((message) async {
    RemoteMessage remoteMessage = RemoteMessage(
      data: message.data,
      notification: RemoteNotification(
        title: message.data['title'] ?? '',
        body: message.data['body'] ?? '',
      ),
    );

    NotificationService.showNotification(notification: remoteMessage);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    RemoteMessage remoteMessage = RemoteMessage(
      data: message.data,
      notification: RemoteNotification(
        title: message.data['title'] ?? '',
        body: message.data['body'] ?? '',
      ),
    );

    NotificationService.showNotification(notification: remoteMessage);
  });

  await MainBinding().dependencies();
  HttpOverrides.global = MyHttpOverrides();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeMode _getSavedThemeMode() {
    final box = GetStorage();
    final darkModeKey = box.read(BoxKeys.darkMode);
    if (darkModeKey == null) {
      box.write(BoxKeys.darkMode, "0");
      return ThemeMode.light;
    }
    return darkModeKey == "1" ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return ToastificationWrapper(
            child: GetMaterialApp(
              title: 'Waiver Client',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: _getSavedThemeMode(),
              debugShowCheckedModeBanner: false,
              initialRoute: AppRoutes.splash,
              getPages: AppRoutes.appPages,
            ),
          );
        });
  }
}

Future<void> requestPermissions() async {
  try {
    if (Platform.isIOS) {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } else {
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
    }

    LocationPermission locationPermission = await Geolocator.checkPermission();
    if (locationPermission == LocationPermission.denied) {
      locationPermission = await Geolocator.requestPermission();
    }
    if (locationPermission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    // String? fcmToken = await FirebaseMessaging.instance.getToken();
    // print("FCM Token after permissions: $fcmToken");
  } catch (e) {
    log("Error requesting permissions: $e");
  }
}

final box = GetStorage();

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}
