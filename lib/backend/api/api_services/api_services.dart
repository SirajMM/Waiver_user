import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/backend/model/booking/booking_model.dart';
import 'package:waiver_user/backend/model/coupons/coupons_model.dart';
import 'package:waiver_user/backend/model/faq/faq_model.dart';
import 'package:waiver_user/backend/model/favourite/favourites_model.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/backend/model/log_in/login_model.dart';
import 'package:waiver_user/backend/model/my_rides/my_rides_model.dart';
import 'package:waiver_user/backend/model/notification/notification_model.dart';
import 'package:waiver_user/backend/model/otp/otp_model.dart';
import 'package:waiver_user/backend/model/plan_ride/plan_ride_model.dart';
import 'package:waiver_user/backend/model/preference/preferences_model.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/backend/model/ride_option/ride_options_model.dart';
import 'package:waiver_user/backend/model/ride_start/ride_start_model.dart';
import 'package:waiver_user/backend/model/settings/settings_model.dart';
import 'package:waiver_user/backend/model/setup_account/setup_account_model.dart';
import 'package:waiver_user/backend/model/trip_help/trip_help_model.dart';
import 'package:waiver_user/backend/model/trip_start/trip_start_model.dart';
import 'package:waiver_user/backend/model/user_heip/user_help_model.dart';
import 'package:waiver_user/backend/model/vehicles/vehicles_model.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/logger.dart';
import 'package:waiver_user/main.dart';
import 'package:waiver_user/backend/model/subscrption/subscription_model.dart';

import '../../model/refer/refer_model.dart';
import '../../model/scheduled_rides/scheduled_ride_model.dart';

class ApiServices extends GetxService {
  final String appBaseUrl;
  ApiServices({required this.appBaseUrl});
  static String getToken() {
    return "Bearer ${box.read(BoxKeys.token)}";
    // return "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzE5NTc0NjA4LCJpYXQiOjE3MTY5ODI2MDgsImp0aSI6IjY3NWU4OTMyNGNiZTQ5YWE4YWViMThkYTY2YzRlMzBlIiwidXNlcl9pZCI6IjYyZDFmMDcxLTVjMzItNGQ2ZS1iZDZhLTlkYWUyZWVmZDY0ZCJ9.1Krkj-CASlNaIQ2af7yKFFL8FGPRQggp7ALEHrNxELI";
  }

  static String regToken() {
    return "Bearer ${BoxKeys.registerToken}";
    // return "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzE5NTc0NjA4LCJpYXQiOjE3MTY5ODI2MDgsImp0aSI6IjY3NWU4OTMyNGNiZTQ5YWE4YWViMThkYTY2YzRlMzBlIiwidXNlcl9pZCI6IjYyZDFmMDcxLTVjMzItNGQ2ZS1iZDZhLTlkYWUyZWVmZDY0ZCJ9.1Krkj-CASlNaIQ2af7yKFFL8FGPRQggp7ALEHrNxELI";
  }

  static Future<GetPredictionsResponseModel> getSuggestion(
      {required Map<String, dynamic> queryParameters}) async {
    var response = await Interceptor().get(Uri.https(AppUrls.mapGoogleapisBase,
        AppUrls.googleMapAutocomplete, queryParameters));

    if (response.statusCode == 200) {
      return getPredictionsResponseModelFromJson(response.body);
    } else {
      throw HttpException('Failed to load data');
    }
  }

  static Future<SendPhoneOtpResponseModel> sendPhoneOtp(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.sendPhoneOtp),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body);

    // if (response.statusCode == 200) {
    return sendPhoneOtpResponseModelFromJson(response.body);
    // } else {
    //   throw HttpException(response.body);
    // }
  }

  static Future<VerifyOtpResponseModel> phoneAuth(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.phoneAuth),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body);

    if (response.statusCode == 200) {
      return verifyOtpResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetNotificationsResponseModel> getNotifications() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.notifications),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getNotificationsResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetVehicles> getVehicles() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.vehicles),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getVehiclesFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GoogleLocationResponse> getCurrentLocation(
      double latitude, double longitude) async {
    http.Response response = await http.get(
      Uri.parse(
          "${AppUrls.googleLocationUrl}$latitude,$longitude${AppUrls.googleApiKeyUrl}"),
    );

    //
    if (response.statusCode == 200) {
      return googleLocationResponseFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetHelpCategoriesResponseModel> getHelpCategories() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.helpCategories),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getHelpCategoriesResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<FaqResponseModel> getFaqs(
      {required Map<String, String> queryParameter}) async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.faqs, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return faqResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<UpdatePreferenceResponseModel> savePreference(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().put(
      Uri.https(
        AppUrls.base,
        AppUrls.savePreference,
      ),
      body: body,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return updatePreferenceResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<UpdatePreferenceResponseModel> getPreference() async {
    http.Response response = await Interceptor().get(
      Uri.https(
        AppUrls.base,
        AppUrls.savePreference,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return updatePreferenceResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<LogoutResponseModel> logout(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
      Uri.https(
        AppUrls.base,
        AppUrls.logout,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return logoutResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<LogoutResponseModel> deleteAccount(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
      Uri.https(
        AppUrls.base,
        AppUrls.deleteAccount,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return logoutResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<SetupAccountResponseModel> registerAccount(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.profile),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": regToken()
        },
        body: body);

    if (response.statusCode == 200) {
      return setupAccountResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RideOptionsResponse> getRideOptions(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.getRideOptions),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));

    if (response.statusCode == 200) {
      return rideOptionsResponseFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<BookRideResponse> bookRide(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.bookRide),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return bookRideResponseFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<BookRideResponse> bookFavRide(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.bookFavRide),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return bookRideResponseFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetRidesResponseModel> getRides(
      {required Map<String, dynamic> queryParameter}) async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.rides, queryParameter),
      headers: {
        'Content-Type': 'application/json',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getRidesResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<AddFavoriteDriverResponseModel> addFavoriteDriver(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.addFavoriteDriver),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);

    if (response.statusCode == 200) {
      return addFavoriteDriverResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<AddFavoriteDriverResponseModel> removeFavoriteDriver(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.removeFavoriteDriver),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);

    if (response.statusCode == 200) {
      return addFavoriteDriverResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetFavoriteDriversResponseModel> getFavoriteDrivers() async {
    http.Response response = await Interceptor().get(
      Uri.https(
        AppUrls.base,
        AppUrls.favoriteDrivers,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getFavoriteDriversResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<SubscriptionTypes> getSubscriptionsTypes() async {
    http.Response response = await Interceptor().get(
      Uri.https(
        AppUrls.base,
        AppUrls.subscriptionTypes,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return subscriptionTypesFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RideDetailsResponseModel> getRideDetails(
      {required Map<String, String> queryParameter}) async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.rideDetails, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return RideDetailsResponseModel.fromRawJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RideDetailsResponseModel> latestActiveRide() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.latestActiveRide),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );

    if (response.statusCode == 200) {
      return RideDetailsResponseModel.fromRawJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RideOtpModel> getRideOtp(
      {required Map<String, dynamic> queryParameter}) async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.getRideOtp, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return rideOtpModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RidePaymentresponseModel> getRidePayment(
      {required Map<String, dynamic> queryParameter}) async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.getRidePayment, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return ridePaymentresponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetVehicleTypeResponseModel> getVehicleTypes() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.vehicleTypes),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getVehicleTypeResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<AddvehicleResponseModel> addVehicle(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.addVehicle),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));

    if (response.statusCode == 200) {
      return addvehicleResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetProfileResponseModel> getProfile() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.profile),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getProfileResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<EditProfileResponseModel> editProfile(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().put(
        Uri.https(AppUrls.base, AppUrls.editProfile),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);

    if (response.statusCode == 200) {
      return editProfileResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<CouponResponseModel> getCoupon() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.coupon),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return couponResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<RemoveVehicleResponseModel> removeVehicle(
      {required Map<String, String> body}) async {
    http.Response response = await Interceptor().post(
        Uri.https(AppUrls.base, AppUrls.removeVehicle),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);

    if (response.statusCode == 200) {
      return removeVehicleResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<GetTransmissionTypeResponseModel> getTransmissionTypes() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.transmissionTypes),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return getTransmissionTypeResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<TripCancelResponseModel> getRideCancelReasons() async {
    http.Response response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.tripCancelReasons),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );

    if (response.statusCode == 200) {
      return tripCancelResponseModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<InviteFriendsResponse> getReferralCode() async {
    final response = await http.get(
      Uri.https(AppUrls.base, AppUrls.getReferralCode),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken(),
      },
    );

    if (response.statusCode == 200) {
      return InviteFriendsResponse.fromJson(json.decode(response.body));
    } else {
      throw HttpException("Failed to load referral code");
    }
  }

  static Future<CancelRideModel> cancelRide(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().put(
      Uri.https(AppUrls.base, AppUrls.cancelRide),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );

    if (response.statusCode == 200) {
      return cancelRideFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<PaymentSuccessModel> paymentSuccess(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
      Uri.https(AppUrls.base, AppUrls.paymentSuccess),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );

    if (response.statusCode == 200) {
      return paymentSuccessModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  // static Future<PaymentSuccessModel> setPaymentType(
  //     {required Map<String, dynamic> body}) async {
  //   http.Response response = await Interceptor().post(
  //     Uri.https(AppUrls.base, AppUrls.paymentType),
  //     body: json.encode(body),
  //     headers: {
  //       "Authorization": getToken(),
  //       'Content-Type': 'application/json'
  //     },
  //   );
  //
  //
  //
  //   if (response.statusCode == 200) {
  //     return paymentSuccessModelFromJson(response.body);
  //   } else {
  //     throw HttpException(response.body);
  //   }
  // }

  static Future<PaymentSuccessModel> cashPayment(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
      Uri.https(AppUrls.base, AppUrls.cashPayment),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );

    if (response.statusCode == 200) {
      return paymentSuccessModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<PaymentChangeModel> changePaymentType(
      {required Map<String, dynamic> body}) async {
    http.Response response = await Interceptor().post(
      Uri.https(AppUrls.base, AppUrls.paymentTypePushNotification),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );

    if (response.statusCode == 200) {
      return paymentChangeModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<http.Response> postReview(
      {required Map<String, dynamic> body}) async {
    return await Interceptor().post(
      Uri.https(AppUrls.base, AppUrls.reviewRide),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
  }

  static Future<ScheduledRideModel> getScheduledRides() async {
    final response = await Interceptor().get(
      Uri.https(AppUrls.base, AppUrls.getScheduledRides),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    if (response.statusCode == 200) {
      return scheduledRideModelFromJson(response.body);
    } else {
      throw HttpException(response.body);
    }
  }

  static Future<http.Response> cancelScheduledRide({required String id}) async {
    Map<String, String> body = {"ride_status": "CRSD"};
    return await Interceptor().put(
      Uri.https(AppUrls.base, "${AppUrls.cancelScheduledRide}$id/"),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
  }

  static Future<http.Response> changeScheduledRideStatus(
      {required String id, required String rideStatus}) async {
    Map<String, String> body = {
      "ride_status": rideStatus,
      "ride_id": id,
    };
    return await Interceptor().put(
      Uri.https(AppUrls.base, "${AppUrls.changeScheduledRideStatus}"),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
  }
}
