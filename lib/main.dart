import 'dart:developer';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:toastification/toastification.dart';
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/core/app_icon/app_icon_manager.dart';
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
  await GetStorage.init();
  NotificationService.backgroundNotificationHandles(notification: message);
  log("Handling a background message");
}

/// Startup rule: only work the FIRST FRAME depends on runs before [runApp].
/// Nothing here may wait on a system dialog: permission prompts shown before the first
/// frame can fail to appear on some OEM ROMs (e.g. Vivo), leaving a blank screen forever.
/// Permissions are requested by the splash flow, over the rendered splash screen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Debug builds only: lets developers reach test servers with self-signed certificates.
  // Release/profile builds keep normal TLS certificate checks (production has a valid certificate).
  if (kDebugMode) HttpOverrides.global = MyHttpOverrides();

  // Needed before the first frame: storage (theme, auth token) and Firebase (messaging
  // handlers below, remote config on home). Independent, so run them in parallel.
  await Future.wait([
    GetStorage.init(),
    Firebase.initializeApp(
      name: "client",
      options: DefaultFirebaseOptions.currentPlatform,
    ),
  ]);

  // Synchronous registrations, in place before any message can be delivered.
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  startReceivePort();
  FirebaseMessaging.onMessage.listen((message) async {
    RemoteMessage remoteMessage = RemoteMessage(data: message.data);

    NotificationService.showNotification(notification: remoteMessage, doNotShow: Platform.isIOS);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    RemoteMessage remoteMessage = RemoteMessage(
      data: message.data,
    );

    NotificationService.showNotification(notification: remoteMessage);
  });

  MainBinding().dependencies();
  runApp(const MyApp());

  // Not needed for the first frame. Started now, never awaited here; showing a
  // notification awaits this same Future, so an early message can't race it.
  NotificationService.ensureInitialized();

  // Seasonal launcher icon from Remote Config. Runs in the background and never
  // throws, so it can't delay or break startup.
  Get.find<AppIconManager>().start();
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
              debugShowCheckedModeBanner: AppUrls.currentEnvironment == Environment.uat,
              initialRoute: AppRoutes.splash,
              getPages: AppRoutes.appPages,
            ),
          );
        });
  }
}

final box = GetStorage();

/// Accepts any TLS certificate. Insecure: installed only in debug builds (see [main]).
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}
