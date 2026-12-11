import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/backend/parser/coupons/coupons_parser.dart';
import 'package:waiver_user/backend/parser/faq/faq_parser.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
import 'package:waiver_user/backend/parser/log_in/login_parser.dart';
import 'package:waiver_user/backend/parser/my_rides/my_rides_parser.dart';
import 'package:waiver_user/backend/parser/notification/notification_parser.dart';
import 'package:waiver_user/backend/parser/otp/otp_parser.dart';
import 'package:waiver_user/backend/parser/plan_ride/plan_ride_parser.dart';
import 'package:waiver_user/backend/parser/preference/preference_parser.dart';
import 'package:waiver_user/backend/parser/profile/profile_parser.dart';
import 'package:waiver_user/backend/parser/refer/refer_parser.dart';
import 'package:waiver_user/backend/parser/ride_option/ride_options_parser.dart';
import 'package:waiver_user/backend/parser/ride_start/ride_start_parser.dart';
import 'package:waiver_user/backend/parser/settings/settings_parser.dart';
import 'package:waiver_user/backend/parser/setup_account/setup_account_parser.dart';
import 'package:waiver_user/backend/parser/side_menu/side_menu_parser.dart';
import 'package:waiver_user/backend/parser/sign_in/signin_parser.dart';
import 'package:waiver_user/backend/parser/splash/splash_parser.dart';
import 'package:waiver_user/backend/parser/subscrption/subscription_parser.dart';
import 'package:waiver_user/backend/parser/trip_help/trip_help_parser.dart';
import 'package:waiver_user/backend/parser/trip_start/trip_start_parser.dart';
import 'package:waiver_user/backend/parser/user_heip/user_help_parser.dart';
import 'package:waiver_user/backend/parser/vehicles/vehicles_parser.dart';
import 'package:waiver_user/core/app_icon/app_icon_manager.dart';

import '../backend/parser/booking/booking_parser.dart';
import '../backend/parser/favourite/favourite_parser.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<GetStorage>(GetStorage(), permanent: true);
    Get.lazyPut(() => ApiServices(appBaseUrl: AppUrls.base), fenix: true);
    Get.lazyPut(() => SplashParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => SignInParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => LoginParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => OtpParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => SetupAccountParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => BookingParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => PlanRideParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => SideMenuParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => RideOptionsParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => RideStartParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => ProfileParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => TripHelpParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => NotificationParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => SettingsParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => CouponsParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => PreferencesParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => VehiclesParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => HomeParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => HelpParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => TripStartParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => MyRidesParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => FavouritesParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => ReferParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => SubscriptionParser(apiService: Get.find()), fenix: true);
    Get.lazyPut(() => FaqParser(apiService: Get.find()), fenix: true);
    // App-wide and lifecycle-aware; started from main() after runApp.
    Get.put<AppIconManager>(AppIconManager(), permanent: true);
  }
}
