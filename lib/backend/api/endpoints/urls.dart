class WebSocketUrl {
  // static String base = "wss://api.waiverapp.in";
  static String base = "wss://${AppUrls.base}";
  static String liveLocation = "/ws/live-location/?";
}

enum Environment { uat, production }

class AppUrls {
  static Environment currentEnvironment = Environment.production;

  static String get base {
    switch (currentEnvironment) {
      case Environment.uat:
        return "testwaiverapp.xyz";
      case Environment.production:
        return "api.waiverapp.in";
    }
  }

  static String get scheme {
    switch (currentEnvironment) {
      case Environment.uat:
        return 'https';
      case Environment.production:
        return 'https';
    }
  }

  static Uri getUri(String unencodedPath, [Map<String, dynamic>? queryParameters]) {
    if (scheme == 'http') {
      return Uri.http(base, unencodedPath, queryParameters);
    } else {
      return Uri.https(base, unencodedPath, queryParameters);
    }
  }

  static String mapGoogleapisBase = "maps.googleapis.com";

  /// Image Base
  static String get baseUrlForImage {
    switch (currentEnvironment) {
      case Environment.uat:
        return "http://139.59.59.246";
      case Environment.production:
        return "https://api.waiverapp.in";
    }
  }

  static String googleLocationUrl = "https://maps.googleapis.com/maps/api/geocode/json?latlng=";
  static String googleApiKeyUrl = "&key=AIzaSyCLEfEp-SLiapNoQ9waRFFDFun4g-HawU8";
  static String googleMapAutocomplete = "/maps/api/place/autocomplete/json";
  static String geoCodingApi = "maps/api/geocode/json";
  static String sendPhoneOtp = "/api/v1/core/send-phone-otp/";
  static String setupAccount = "/api/v1/customer/register/";
  static String getRideOptions = "/api/v1/ride/get-ride-options/";
  // static String bookRide = "/api/v1/ride/book-ride/";
  static String bookRide = "/api/v2/user/book-ride/";
  static String phoneAuth = "/api/v1/core/phone-auth/";
  // static String createProfile = "/api/v1/core/profile/";
  static String states = "/api/v1/core/states/";
  static String latestActiveRide = "/api/v1/ride/passenger-latest-active-ride/";
  static String districts = "/api/v1/core/state-districts/";
  static String workLocations = "/api/v1/core/work-locations/";
  static String workExperience = "/api/v1/core/work-experience/";
  static String vehicleTypes = "api/v1/core/vehicle-types/";
  static String transmissionTypes = "/api/v1/core/transmission-types/";
  static String document = "/api/v1/core/document/";
  static String profileImage = "/api/v1/core/profile-image/";
  static String bankAccount = "/api/v1/core/bank-account/";
  static String banks = "/api/v1/core/banks/";
  // static String profile = "/api/v1/customer/profile/";
  static String profile = "/api/v2/profile/";
  static String savePreference = "/api/v1/core/save-preference/";
  static String logout = "/api/v1/core/logout/";
  static String deleteAccount = "/api/v1/core/delete-account/";
  static String earningStatus = "/api/v1/home/earnings-stat";
  static String reviewsStatus = "/api/v1/home/reviews-stat/";
  static String reviews = "/api/v1/home/reviews/";
  static String rides = "/api/v1/home/passenger-rides/";
  static String notifications = "/api/v1/home/notifications/";
  static String vehicles = "/api/v1/customer/vehicles/";
  static String helpCategories = "/api/v1/home/help-categories/";
  static String faqs = "/api/v1/home/faqs/";
  static String earnings = "/api/v1/home/earnings/";
  static String getRides = "/api/v1/customer/get-rides-for-favourite-drivers/";
  static String addFavoriteDriver = "/api/v1/customer/add-favourite-driver/";
  static String favoriteDrivers = "/api/v1/customer/favourite-drivers/";
  static String subscriptionTypes = "/api/v1/customer/subscription-plan-types/";
  static String rideDetails = "/api/v1/ride/ride-details-user/";
  static String getRideOtp = "/api/v1/ride/get-customer-ride-otp/";
  static String getRideTip = "/api/v1/ride/add-tip/";
  static String getRidePayment = "/api/v1/ride/ride-payment/";
  static String addVehicle = "/api/v1/customer/add-vehicle/";
  // static String editProfile = "/api/v1/customer/edit-profile/";
  static String editProfile = "/api/v2/profile/";
  static String removeVehicle = "/api/v1/customer/remove-vehicle/";
  static String coupon = "/api/v1/customer/coupons/";
  static String appBanners = "/api/v1/customer/app-banners/";
  static String cancelRide = "/api/v1/ride/cancel-ride-user/";
  static String paymentSuccess = "/api/v1/ride/ride-payment/success/";
  static String paymentType = "/api/v1/ride/payment-type/";
  static String paymentTypePushNotification = "/api/v1/ride/payment-type-push-notifcation/";
  static String cashPayment = "/api/v1/ride/cash-payment/";
  static String removeFavoriteDriver = "/api/v1/customer/remove-favourite-driver/";
  static String tripCancelReasons = "/api/v1/ride/user-ride-cancel-reasons/";
  static String getReferralCode = "/api/v1/home/referral/";
  static String reviewRide = "/api/v2/user/review-ride/";
  static String bookFavRide = "/api/v2/user/book-favourite-ride/";
  static String getScheduledRides = "/api/v2/scheduled-rides/list/";
  static String cancelScheduledRide = "/api/v2/scheduled-rides/cancel/";
  static String changeScheduledRideStatus = "/api/v2/change-scheduled-ride-status/";
}
