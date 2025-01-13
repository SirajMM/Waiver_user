import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/backend/model/booking/booking_model.dart';
import 'package:waiver_user/backend/model/coupons/coupons_model.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/backend/model/log_in/login_model.dart';
import 'package:waiver_user/backend/model/otp/otp_model.dart';
import 'package:waiver_user/backend/model/plan_ride/plan_ride_model.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/backend/model/ride_option/ride_options_model.dart';
import 'package:waiver_user/backend/model/ride_start/ride_start_model.dart';
import 'package:waiver_user/backend/model/setup_account/setup_account_model.dart';
import 'package:waiver_user/backend/model/trip_help/trip_help_model.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';
import 'package:waiver_user/view/settings/settings_model.dart';
import 'package:waiver_user/view/trip_start/trip_start_model.dart';
import 'package:waiver_user/view/vehicles/vehicles_model.dart';

class ApiServices extends GetxService {
  final String appBaseUrl;
  ApiServices({required this.appBaseUrl});
  static String getToken() {
    log("Bearer ${box.read(BoxKeys.token)}");
    return "Bearer ${box.read(BoxKeys.token)}";
    // return "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzE5NTc0NjA4LCJpYXQiOjE3MTY5ODI2MDgsImp0aSI6IjY3NWU4OTMyNGNiZTQ5YWE4YWViMThkYTY2YzRlMzBlIiwidXNlcl9pZCI6IjYyZDFmMDcxLTVjMzItNGQ2ZS1iZDZhLTlkYWUyZWVmZDY0ZCJ9.1Krkj-CASlNaIQ2af7yKFFL8FGPRQggp7ALEHrNxELI";
  }

  static Future<GetPredictionsResponseModel> getSuggestion(
      {required Map<String, dynamic> queryParameters}) async {
    var response = await http.get(Uri.https(AppUrls.mapGoogleapisBase,
        AppUrls.googleMapAutocomplete, queryParameters));
    log(response.body.toString());
    if (response.statusCode == 200) {
      return getPredictionsResponseModelFromJson(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  static Future<SendPhoneOtpResponseModel> sendPhoneOtp(
      {required Map<String, String> body}) async {
    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.sendPhoneOtp),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body);
    log("${Uri.https(AppUrls.base, AppUrls.sendPhoneOtp)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.sendPhoneOtp)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.sendPhoneOtp)}===============>${response.body}");
    // if (response.statusCode == 200) {
    return sendPhoneOtpResponseModelFromJson(response.body);
    // } else {
    //   throw Exception(response.body);
    // }
  }

  static Future<VerifyOtpResponseModel> phoneAuth(
      {required Map<String, String> body}) async {
    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.phoneAuth),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body);
    log("${Uri.https(AppUrls.base, AppUrls.phoneAuth)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.phoneAuth)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.phoneAuth)}===============>${response.body}");
    // if (response.statusCode == 200) {
    return verifyOtpResponseModelFromJson(response.body);
    // } else {
    //   throw HttpException(response.body);
    // }
  }

  // static Future<GetNotificationsResponseModel> getNotifications() async {
  //   http.Response response = await http.get(
  //     Uri.https(AppUrls.base, AppUrls.notifications),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.notifications)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.notifications)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return getNotificationsResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  static Future<GetVehicles> getVehicles() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.vehicles),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.vehicles)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.vehicles)}===============>${response.body}");
    if (response.statusCode == 200) {
      return getVehiclesFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<GoogleLocationResponse> getCurrentLocation(
      double latitude, double longitude) async {
    http.Response response = await http.get(
      Uri.parse(
          "${AppUrls.googleLocationUrl}$latitude,$longitude${AppUrls.googleApiKeyUrl}"),
    );
    log("${Uri.parse("${AppUrls.googleLocationUrl}$latitude,$longitude${AppUrls.googleApiKeyUrl}")}===============>${response.body}");
    // log("${Uri.parse("${AppUrls.googleLocationUrl}$latitude,$longitude${AppUrls.googleApiKeyUrl}")}===============>${response.body}");
    if (response.statusCode == 200) {
      return googleLocationResponseFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  // static Future<GetHelpCategoriesResponseModel> getHelpCategories() async {
  //   http.Response response = await http.get(
  //     Uri.https(AppUrls.base, AppUrls.helpCategories),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.helpCategories)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.helpCategories)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return getHelpCategoriesResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<FaqResponseModel> getFaqs(
  //     {required Map<String, String> queryParameter}) async {
  //   http.Response response = await http.get(
  //     Uri.https(AppUrls.base, AppUrls.faqs, queryParameter),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.faqs)}===============>$queryParameter");
  //   log("${Uri.https(AppUrls.base, AppUrls.faqs)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.faqs)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return faqResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<UpdatePreferenceResponseModel> savePreference(
  //     {required Map<String, String> body}) async {
  //   http.Response response = await http.put(
  //     Uri.https(
  //       AppUrls.base,
  //       AppUrls.savePreference,
  //     ),
  //     body: body,
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.savePreference)}===============>$body");
  //   log("${Uri.https(AppUrls.base, AppUrls.savePreference)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.savePreference)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return updatePreferenceResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<UpdatePreferenceResponseModel> getPreference() async {
  //   http.Response response = await http.get(
  //     Uri.https(
  //       AppUrls.base,
  //       AppUrls.savePreference,
  //     ),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.savePreference)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.savePreference)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return updatePreferenceResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }

  static Future<LogoutResponseModel> logout(
      {required Map<String, String> body}) async {
    http.Response response = await http.post(
      Uri.https(
        AppUrls.base,
        AppUrls.logout,
      ),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.logout)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.logout)}===============>${response.body}");
    if (response.statusCode == 200) {
      return logoutResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  // static Future<LogoutResponseModel> deleteAccount(
  //     {required Map<String, String> body}) async {
  //   http.Response response = await http.post(
  //     Uri.https(
  //       AppUrls.base,
  //       AppUrls.deleteAccount,
  //     ),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.deleteAccount)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.deleteAccount)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return logoutResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }

  static Future<SetupAccountResponseModel> registerAccount(
      {required Map<String, String> body}) async {
    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.setupAccount),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);
    log("${Uri.https(AppUrls.base, AppUrls.setupAccount)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.setupAccount)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.setupAccount)}===============>${response.body}");
    if (response.statusCode == 200) {
      Get.toNamed(AppRoutes.getLocation());
      return setupAccountResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<RideOptionsResponse> getRideOptions(
      {required Map<String, dynamic> body}) async {
    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.getRideOptions),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));
    log("${Uri.https(AppUrls.base, AppUrls.getRideOptions)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.getRideOptions)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.getRideOptions)}===============>${response.body}");
    if (response.statusCode == 200) {
      return rideOptionsResponseFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<BookRideResponse> bookRide(
      {required Map<String, dynamic> body}) async {
    log("${Uri.https(AppUrls.base, AppUrls.bookRide)}===============>$body");

    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.bookRide),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));
    log("${Uri.https(AppUrls.base, AppUrls.bookRide)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.bookRide)}===============>${response.body}");
    if (response.statusCode == 200) {
      return bookRideResponseFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  // static Future<GetRidesResponseModel> getRides(
  //     {required Map<String, dynamic> queryParameter}) async {
  //   http.Response response = await http.get(
  //     Uri.https(AppUrls.base, AppUrls.rides, queryParameter),
  //     headers: {
  //       'Content-Type': 'application/json',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.rides, queryParameter)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.rides)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return getRidesResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<AddFavoriteDriverResponseModel> addFavoriteDriver(
  //     {required Map<String, String> body}) async {
  //   http.Response response = await http.post(
  //       Uri.https(AppUrls.base, AppUrls.addFavoriteDriver),
  //       headers: {
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //         "Authorization": getToken()
  //       },
  //       body: body);
  //   log("${Uri.https(AppUrls.base, AppUrls.addFavoriteDriver)}===============>$body");
  //   log("${Uri.https(AppUrls.base, AppUrls.addFavoriteDriver)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.addFavoriteDriver)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return addFavoriteDriverResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<AddFavoriteDriverResponseModel> removeFavoriteDriver(
  //     {required Map<String, String> body}) async {
  //   http.Response response = await http.post(
  //       Uri.https(AppUrls.base, AppUrls.removeFavoriteDriver),
  //       headers: {
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //         "Authorization": getToken()
  //       },
  //       body: body);
  //   log("${Uri.https(AppUrls.base, AppUrls.removeFavoriteDriver)}===============>$body");
  //   log("${Uri.https(AppUrls.base, AppUrls.removeFavoriteDriver)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.removeFavoriteDriver)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return addFavoriteDriverResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<GetFavoriteDriversResponseModel> getFavoriteDrivers() async {
  //   http.Response response = await http.get(
  //     Uri.https(
  //       AppUrls.base,
  //       AppUrls.favoriteDrivers,
  //     ),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.favoriteDrivers)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.favoriteDrivers)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return getFavoriteDriversResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }
  //
  // static Future<SubscriptionTypes> getSubscriptionsTypes() async {
  //   http.Response response = await http.get(
  //     Uri.https(
  //       AppUrls.base,
  //       AppUrls.subscriptionTypes,
  //     ),
  //     headers: {
  //       'Content-Type': 'application/x-www-form-urlencoded',
  //       "Authorization": getToken()
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.subscriptionTypes)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.subscriptionTypes)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return subscriptionTypesFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }

  static Future<RideDetailsResponseModel> getRideDetails(
      {required Map<String, String> queryParameter}) async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.rideDetails, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.rideDetails, queryParameter)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.rideDetails, queryParameter)}===============>${response.body}");
    if (response.statusCode == 200) {
      return RideDetailsResponseModel.fromRawJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<RideDetailsResponseModel> latestActiveRide() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.latestActiveRide),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.latestActiveRide)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.latestActiveRide)}===============>${response.body}");
    if (response.statusCode == 200) {
      return RideDetailsResponseModel.fromRawJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<RideOtpModel> getRideOtp(
      {required Map<String, dynamic> queryParameter}) async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.getRideOtp, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.getRideOtp, queryParameter)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.getRideOtp, queryParameter)}===============>${response.body}");
    if (response.statusCode == 200) {
      return rideOtpModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<RidePaymentresponseModel> getRidePayment(
      {required Map<String, dynamic> queryParameter}) async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.getRidePayment, queryParameter),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.getRidePayment, queryParameter)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.getRidePayment, queryParameter)}===============>${response.body}");
    if (response.statusCode == 200) {
      return ridePaymentresponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<GetVehicleTypeResponseModel> getVehicleTypes() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.vehicleTypes),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.vehicleTypes)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.vehicleTypes)}===============>${response.body}");
    if (response.statusCode == 200) {
      return getVehicleTypeResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<AddvehicleResponseModel> addVehicle(
      {required Map<String, dynamic> body}) async {
    log("${Uri.https(AppUrls.base, AppUrls.addVehicle)}===============>$body");

    http.Response response = await http.post(
        Uri.https(AppUrls.base, AppUrls.addVehicle),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": getToken()
        },
        body: json.encode(body));
    log("${Uri.https(AppUrls.base, AppUrls.addVehicle)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.addVehicle)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.addVehicle)}===============>${response.body}");
    if (response.statusCode == 200) {
      return addvehicleResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<GetProfileResponseModel> getProfile() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.profile),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.profile)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.profile)}===============>${response.body}");
    if (response.statusCode == 200) {
      return getProfileResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<EditProfileResponseModel> editProfile(
      {required Map<String, String> body}) async {
    http.Response response = await http.put(
        Uri.https(AppUrls.base, AppUrls.editProfile),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          "Authorization": getToken()
        },
        body: body);
    log("${Uri.https(AppUrls.base, AppUrls.editProfile)}===============>$body");
    log("${Uri.https(AppUrls.base, AppUrls.editProfile)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.editProfile)}===============>${response.body}");
    if (response.statusCode == 200) {
      return editProfileResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<CouponResponseModel> getCoupon() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.coupon),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.coupon)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.coupon)}===============>${response.body}");
    if (response.statusCode == 200) {
      return couponResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  // static Future<RemoveVehicleResponseModel> removeVehicle(
  //     {required Map<String, String> body}) async {
  //   http.Response response = await http.post(
  //       Uri.https(AppUrls.base, AppUrls.removeVehicle),
  //       headers: {
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //         "Authorization": getToken()
  //       },
  //       body: body);
  //   log("${Uri.https(AppUrls.base, AppUrls.removeVehicle)}===============>$body");
  //   log("${Uri.https(AppUrls.base, AppUrls.removeVehicle)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.removeVehicle)}===============>${response.body}");
  //   if (response.statusCode == 200) {
  //     return removeVehicleResponseModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }

  static Future<GetTransmissionTypeResponseModel> getTransmissionTypes() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.transmissionTypes),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.transmissionTypes)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.transmissionTypes)}===============>${response.body}");
    if (response.statusCode == 200) {
      return getTransmissionTypeResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<TripCancelResponseModel> getRideCancelReasons() async {
    http.Response response = await http.get(
      Uri.https(AppUrls.base, AppUrls.tripCancelReasons),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        "Authorization": getToken()
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.tripCancelReasons)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.tripCancelReasons)}===============>${response.body}");
    if (response.statusCode == 200) {
      return tripCancelResponseModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<CancelRideModel> cancelRide(
      {required Map<String, dynamic> body}) async {
    http.Response response = await http.put(
      Uri.https(AppUrls.base, AppUrls.cancelRide),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.cancelRide)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.cancelRide)}===============>${response.body}");
    log("${Uri.https(AppUrls.base, AppUrls.cancelRide)}===============>$body");
    if (response.statusCode == 200) {
      return cancelRideFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<PaymentSuccessModel> paymentSuccess(
      {required Map<String, dynamic> body}) async {
    http.Response response = await http.post(
      Uri.https(AppUrls.base, AppUrls.paymentSuccess),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.paymentSuccess)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.paymentSuccess)}===============>${response.body}");
    log("${Uri.https(AppUrls.base, AppUrls.paymentSuccess)}===============>$body");
    if (response.statusCode == 200) {
      return paymentSuccessModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  // static Future<PaymentSuccessModel> setPaymentType(
  //     {required Map<String, dynamic> body}) async {
  //   http.Response response = await http.post(
  //     Uri.https(AppUrls.base, AppUrls.paymentType),
  //     body: json.encode(body),
  //     headers: {
  //       "Authorization": getToken(),
  //       'Content-Type': 'application/json'
  //     },
  //   );
  //   log("${Uri.https(AppUrls.base, AppUrls.paymentType)}===============>${response.statusCode}");
  //   log("${Uri.https(AppUrls.base, AppUrls.paymentType)}===============>${response.body}");
  //   log("${Uri.https(AppUrls.base, AppUrls.paymentType)}===============>$body");
  //   if (response.statusCode == 200) {
  //     return paymentSuccessModelFromJson(response.body);
  //   } else {
  //     throw Exception(response.body);
  //   }
  // }

  static Future<PaymentSuccessModel> cashPayment(
      {required Map<String, dynamic> body}) async {
    http.Response response = await http.post(
      Uri.https(AppUrls.base, AppUrls.cashPayment),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.cashPayment)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.cashPayment)}===============>${response.body}");
    log("${Uri.https(AppUrls.base, AppUrls.cashPayment)}===============>$body");
    if (response.statusCode == 200) {
      return paymentSuccessModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }

  static Future<PaymentChangeModel> changePaymentType(
      {required Map<String, dynamic> body}) async {
    http.Response response = await http.post(
      Uri.https(AppUrls.base, AppUrls.paymentTypePushNotification),
      body: json.encode(body),
      headers: {
        "Authorization": getToken(),
        'Content-Type': 'application/json'
      },
    );
    log("${Uri.https(AppUrls.base, AppUrls.paymentTypePushNotification)}===============>${response.statusCode}");
    log("${Uri.https(AppUrls.base, AppUrls.paymentTypePushNotification)}===============>${response.body}");
    log("${Uri.https(AppUrls.base, AppUrls.paymentTypePushNotification)}===============>$body");
    if (response.statusCode == 200) {
      return paymentChangeModelFromJson(response.body);
    } else {
      throw Exception(response.body);
    }
  }
}
