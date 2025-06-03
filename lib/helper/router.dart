import 'package:get/get.dart';
import 'package:waiver_user/backend/binding/booking/booking_binding.dart';
import 'package:waiver_user/backend/binding/coupons/coupons_binding.dart';
import 'package:waiver_user/backend/binding/faq/faq_binding.dart';
import 'package:waiver_user/backend/binding/favourite/favourite_binding.dart';
import 'package:waiver_user/backend/binding/home/home_binding.dart';
import 'package:waiver_user/backend/binding/log_in/login_binding.dart';
import 'package:waiver_user/backend/binding/my_rides/my_rides_binding.dart';
import 'package:waiver_user/backend/binding/notification/notification_binding.dart';
import 'package:waiver_user/backend/binding/otp/otp_binding.dart';
import 'package:waiver_user/backend/binding/plan_ride/plan_ride_binding.dart';
import 'package:waiver_user/backend/binding/preference/preference_binding.dart';
import 'package:waiver_user/backend/binding/profile/profile_binding.dart';
import 'package:waiver_user/backend/binding/refer/refer_binding.dart';
import 'package:waiver_user/backend/binding/ride_option/ride_option_binding.dart';
import 'package:waiver_user/backend/binding/ride_start/ride_start_binding.dart';
import 'package:waiver_user/backend/binding/settings/settings_binding.dart';
import 'package:waiver_user/backend/binding/setup_account/setup_account_binding.dart';
import 'package:waiver_user/backend/binding/sign_in/signin_binding.dart';
import 'package:waiver_user/backend/binding/splash/splash_binding.dart';
import 'package:waiver_user/backend/binding/subscrption/subscription_binding.dart';
import 'package:waiver_user/backend/binding/trip_help/trip_help_binding.dart';
import 'package:waiver_user/backend/binding/trip_start/trip_start_binding.dart';
import 'package:waiver_user/backend/binding/user_heip/user_heip_binding.dart';
import 'package:waiver_user/backend/binding/vehicles/vehicles_binding.dart';
import 'package:waiver_user/controller/trip_details/trip_details_controller.dart';
import 'package:waiver_user/view/booking/booking_view.dart';
import 'package:waiver_user/view/faq/faq_view.dart';
import 'package:waiver_user/controller/faq_listing/faq_listing_controller.dart';
import 'package:waiver_user/view/faq_details/faq_details_controller.dart';
import 'package:waiver_user/view/faq_details/faq_details_view.dart';
import 'package:waiver_user/view/faq_listing/faq_listing_view.dart';
import 'package:waiver_user/view/favourites/favourites_view.dart';
import 'package:waiver_user/view/location/location_view.dart';
import 'package:waiver_user/view/login/login_view.dart';
import 'package:waiver_user/view/my_rides/my_rides_view.dart';
import 'package:waiver_user/view/notification/notification_view.dart';
import 'package:waiver_user/view/otp/otp_view.dart';
import 'package:waiver_user/view/plan_ride/plan_ride_view.dart';
import 'package:waiver_user/view/preferences/preferences_view.dart';
import 'package:waiver_user/view/profile/profile_view.dart';
import 'package:waiver_user/view/refer/refer_view.dart';
import 'package:waiver_user/view/ride_options/ride_options_view.dart';
import 'package:waiver_user/view/ride_start/ride_start_view.dart';
import 'package:waiver_user/view/settings/settings_view.dart';
import 'package:waiver_user/view/setup_account/setup_account_view.dart';
import 'package:waiver_user/view/sign_in/sign_in_view.dart';
import 'package:waiver_user/view/subscription/subscription_view.dart';
import 'package:waiver_user/view/trip_details/trip_details_view.dart';
import 'package:waiver_user/view/trip_help/trip_help_view.dart';
import 'package:waiver_user/view/trip_start/trip_start_view.dart';
import 'package:waiver_user/view/user_help/user_help_view.dart';
import 'package:waiver_user/view/vehicles/vehicles_view.dart';

import '../view/coupons/coupons_view.dart';
import '../view/home/home_view.dart';
import '../view/splash/splash_view.dart';

class AppRoutes {
  static String splash = "/splash";
  static String signIn = "/signIn";
  static String login = "/login";
  static String otp = "/otp";
  static String setupAccount = "/setupAccount";
  static String location = "/location";
  static String home = "/home";
  static String selectLocations = "/planRide";
  static String rideOptions = "/rideOptions";
  static String booking = "/booking";
  static String vehicleDetails = "/vehicleDetails";
  static String tripHelp = "/tripHelp";
  static String tripStart = "/tripStart";
  static String reportIssue = "/reportIssue";
  static String sideMenu = "/sideMenu";
  static String profile = "/profile";
  static String favourites = "/favourites";
  static String vehicles = "/vehicles";
  static String myRides = "/myRides";
  static String tripDetails = "/tripDetails";
  static String refer = "/refer";
  static String notification = "/notification";
  static String userHelp = "/userHelp";
  static String faq = "/faq";
  static String faqDetails = "/faqDetails";
  static String faqListing = "/faqListing";
  static String settings = "/settings";
  static String preferences = "/preferences";
  static String subscription = "/subscription";
  static String coupons = "/coupons";
  static String rideStart = "/rideStart";

  static String getInitialRoute() => splash;
  static String getLoginRoute() => login;
  static String getSignInRoute() => signIn;
  static String getOtpRoute() => otp;
  static String getSetupAccount() => setupAccount;

  static String getLocation() => location;
  static String getHome() => home;
  static String getSelectLocations() => selectLocations;
  static String getRideOptions() => rideOptions;
  static String getBooking() => booking;
  static String getVehicleDetails() => vehicleDetails;
  static String getTripHelp() => tripHelp;
  static String getTripStart() => tripStart;
  static String getReportIssue() => reportIssue;
  static String getSideMenu() => sideMenu;
  static String getProfile() => profile;
  static String getFavourites() => favourites;
  static String getVehicles() => vehicles;
  static String getMyRides() => myRides;
  static String getTripDetails() => tripDetails;
  static String getRefer() => refer;
  static String getNotification() => notification;
  static String getUserHelp() => userHelp;
  static String getFaq() => faq;
  static String getFaqDetails() => faqDetails;
  static String getFaqListing() => faqListing;
  static String getSettings() => settings;
  static String getPreferences() => preferences;
  static String getSubscription() => subscription;
  static String getCoupons() => coupons;
  static String getRideStart() => rideStart;

  static List<GetPage> appPages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
        name: AppRoutes.signIn,
        page: () => const SignInScreen(),
        binding: SignInBinding()),
    GetPage(
        name: AppRoutes.login,
        page: () => const LoginScreen(),
        binding: LoginBinding()),
    GetPage(
        name: AppRoutes.otp,
        page: () => const OtpScreen(),
        binding: OtpBinding()),
    GetPage(
        name: AppRoutes.setupAccount,
        page: () => const SetupAccountScreen(),
        binding: SetupAccountBinding()),

    GetPage(
      name: AppRoutes.location,
      page: () => const LocationScreen(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.home,
      page: () => HomeScreen(),
      binding: HomeBinding(),
      popGesture: false,
    ),
    GetPage(
      name: AppRoutes.selectLocations,
      page: () => const PlanRideScreen(),
      binding: PlanRideBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
        name: AppRoutes.rideOptions,
        page: () => const RideOptionsScreen(),
        binding: RideOptionsBinding()),
    // GetPage(name: AppRoutes.booking, page: () => const BookingScreen(), binding: BookingBinding()),
    // GetPage(
    //     name: AppRoutes.vehicleDetails,
    //     page: () => const VehicleDetailsScreen(),
    //     binding: VehicleDetailsControllerBinding()),
    GetPage(
        name: AppRoutes.tripHelp,
        page: () => const TripHelpScreen(),
        binding: TripHelpBinding()),
    GetPage(
        name: AppRoutes.tripStart,
        page: () => const TripStartScreen(),
        binding: TripStartControllerBinding()),
    // GetPage(
    //     name: AppRoutes.reportIssue,
    //     page: () => const ReportIssueScreen(),
    //     binding: ReportIssueControllerBinding()),
    // GetPage(
    //     name: AppRoutes.sideMenu,
    //     page: () => const SideMenuScreen(),
    //     binding: SideMenuBinding()),
    GetPage(
        name: AppRoutes.profile,
        page: () => const ProfileScreen(),
        binding: ProfileBinding()),
    GetPage(
        name: AppRoutes.favourites,
        page: () => const FavouritesScreen(),
        binding: FavouritesBinding()),
    GetPage(
        name: AppRoutes.vehicles,
        page: () => const VehiclesScreen(),
        binding: VehiclesBinding()),
    GetPage(
        name: AppRoutes.myRides,
        page: () => const MyRidesScreen(),
        binding: MyRidesBinding()),
    GetPage(
        name: AppRoutes.tripDetails,
        page: () => const TripDetailsScreen(),
        binding: TripDetailsControllerBinding()),
    GetPage(
      name: AppRoutes.refer,
      page: () => const ReferScreen(),
      binding: ReferBinding(),
    ),
    GetPage(
        name: AppRoutes.notification,
        page: () => const NotificationScreen(),
        binding: NotificationBinding()),
    GetPage(
        name: AppRoutes.userHelp,
        page: () => const UserHelpScreen(),
        binding: UserHelBinding()),
    GetPage(
        name: AppRoutes.faq,
        page: () => const FaqScreen(),
        binding: FaqBinding()),
    GetPage(
        name: AppRoutes.faqDetails,
        page: () => const FaqDetailsScreen(),
        binding: FaqDetailsControllerBinding()),
    GetPage(
        name: AppRoutes.faqListing,
        page: () => const FaqListingScreen(),
        binding: FaqListingControllerBinding()),
    GetPage(
        name: AppRoutes.settings,
        page: () => const SettingScreen(),
        binding: SettingBinding()),
    GetPage(
        name: AppRoutes.preferences,
        page: () => const PreferencesScreen(),
        binding: PreferencesBinding()),
    GetPage(
        name: AppRoutes.subscription,
        page: () => const SubscriptionScreen(),
        binding: SubscriptionBinding()),
    GetPage(
        name: AppRoutes.coupons,
        page: () => const CouponsScreen(),
        binding: CouponsBinding()),
    GetPage(
        name: AppRoutes.rideStart,
        page: () => const RideStartScreen(),
        binding: RideStartBinding()),
  ];
}
