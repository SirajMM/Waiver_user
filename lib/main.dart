import 'dart:developer';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';

import 'backend/notification_service/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'helper/init.dart';
import 'helper/router.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await GetStorage.init();
  NotificationService.showNotification(notification: message);
  log("Handling a background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await requestPermissions();
  await NotificationService.onInit();
  await Firebase.initializeApp(
    name: "client",
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onMessage.listen((message) async {
    log('awsome notification called');
    NotificationService.showNotification(notification: message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    log('awsome notification called');
    NotificationService.showNotification(notification: message);
  });

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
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
          return GetMaterialApp(
            title: 'Waiver Client',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _getSavedThemeMode(),
            debugShowCheckedModeBanner: false,
            initialRoute: AppRoutes.splash,
            getPages: AppRoutes.appPages,
          );
        });
  }
}

Future<void> requestPermissions() async {
  // Check and request notification permission first
  bool isNotificationDenied = await Permission.notification.isDenied;
  if (isNotificationDenied) {
    await Permission.notification.request();
  }
  LocationPermission locationPermission = await Geolocator.checkPermission();
  if (locationPermission == LocationPermission.denied) {
    locationPermission = await Geolocator.requestPermission();
  }
  if (locationPermission == LocationPermission.deniedForever) {
    await Geolocator.requestPermission();
  }
}

final box = GetStorage();

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
