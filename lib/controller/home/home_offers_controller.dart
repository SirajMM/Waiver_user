import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/main.dart';

/// Banner and greeting state for the home screen: the greeting name, the
/// home "Explore" banners (section A of the app-banners API) and the ride
/// sheet "Explore" banners (section B).
///
/// Kept separate from HomeController so ride logic stays untouched.
/// Failures are silent by design: the banner row simply hides.
class HomeOffersController extends GetxController {
  static const Duration _timeout = Duration(seconds: 15);

  final RxList<AppBanner> banners = <AppBanner>[].obs;
  final RxBool isBannersLoading = false.obs;
  final RxInt currentBannerIndex = 0.obs;
  final RxString firstName = ''.obs;

  /// Section B banners shown in the ride bottom sheet for the current ride.
  final RxList<AppBanner> rideBanners = <AppBanner>[].obs;

  /// Whether the section B request for the current ride is in flight.
  final RxBool isRideBannersLoading = false.obs;

  /// Banner shown in the ride sheet carousel (0-based, wraps with the loop).
  final RxInt currentRideBannerIndex = 0.obs;

  /// The ride the section B banners belong to (or are being fetched for).
  String? _rideBannersFor;

  @override
  void onInit() {
    super.onInit();
    firstName.value = formatFirstName(box.read(BoxKeys.userName)?.toString());
    loadGreetingName();
    loadBanners();
  }

  /// Fetches the user's name from the profile API and caches it so the
  /// greeting renders instantly on the next launch.
  Future<void> loadGreetingName() async {
    try {
      final response = await ApiServices.getProfile().timeout(_timeout);
      final fullName = response.data?.fullname;
      if (fullName != null && fullName.trim().isNotEmpty) {
        box.write(BoxKeys.userName, fullName);
        firstName.value = formatFirstName(fullName);
      }
    } catch (e, s) {
      log('Greeting name load failed', error: e.runtimeType, stackTrace: s);
    }
  }

  /// Loads home-page banners for the user's current position. Without a
  /// location fix the backend resolves the user's default work location.
  Future<void> loadBanners() async {
    if (isBannersLoading.value) return;
    isBannersLoading.value = true;
    try {
      final response = await fetchBanners(AppBannerSection.a, _currentLocationQuery());
      banners.assignAll(response.data.sectionA);
      currentBannerIndex.value = 0;
    } catch (e, s) {
      log('App banners load failed', error: e.runtimeType, stackTrace: s);
    } finally {
      isBannersLoading.value = false;
    }
  }

  /// Loads the ride sheet banners (section B) for [rideId], once per ride.
  ///
  /// Uses the user's current position, like [loadBanners]. Calling it again
  /// for the same ride does nothing, so the cards never change mid-ride; a
  /// new ride id clears the old banners and fetches again. After a failure
  /// the next call for the same ride retries. A response that arrives after
  /// another ride has started is dropped.
  Future<void> loadRideBanners(String rideId) async {
    if (rideId.isEmpty || rideId == _rideBannersFor) return;
    _rideBannersFor = rideId;
    rideBanners.clear();
    currentRideBannerIndex.value = 0;
    isRideBannersLoading.value = true;
    try {
      final response = await fetchBanners(AppBannerSection.b, _currentLocationQuery());
      if (_rideBannersFor != rideId) return;
      rideBanners.assignAll(response.data.sectionB);
    } catch (e, s) {
      log('Ride banners load failed', error: e.runtimeType, stackTrace: s);
      if (_rideBannersFor == rideId) _rideBannersFor = null;
    } finally {
      if (_rideBannersFor == rideId || _rideBannersFor == null) {
        isRideBannersLoading.value = false;
      }
    }
  }

  /// Calls the app-banners API for one [section]. Tests override this to
  /// stay off the network.
  @protected
  @visibleForTesting
  Future<AppBannersResponseModel> fetchBanners(
    AppBannerSection section,
    Map<String, String> query,
  ) =>
      ApiServices.getAppBanners(section: section, queryParameters: query).timeout(_timeout);

  /// `lat`/`long` of the last location fix, or empty when there is none.
  Map<String, String> _currentLocationQuery() {
    final location = AppConstants.locationData;
    final query = <String, String>{};
    if (location?.latitude != null && location?.longitude != null) {
      query['lat'] = location!.latitude!.toStringAsFixed(6);
      query['long'] = location.longitude!.toStringAsFixed(6);
    }
    return query;
  }

  /// Opens the banner's link in an in-app browser (Custom Tab / Safari view).
  ///
  /// Does nothing when the banner has no valid `http`/`https` link. Failures
  /// are logged (type only, no URL) and never shown, matching the silent
  /// behaviour of the rest of the offers row.
  Future<void> openBanner(AppBanner banner) async {
    final uri = banner.redirectUri;
    if (uri == null || _isOpeningLink) return;
    _isOpeningLink = true; // a double tap must not open two tabs
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (!opened) log('Banner link could not be opened');
    } catch (e, s) {
      log('Banner link open failed', error: e.runtimeType, stackTrace: s);
    } finally {
      _isOpeningLink = false;
    }
  }

  bool _isOpeningLink = false;

  /// "ANSWIF KHAN" → "Answif". Names are stored upper-case by the backend.
  static String formatFirstName(String? fullName) {
    final first = (fullName ?? '').trim().split(RegExp(r'\s+')).first;
    if (first.isEmpty) return '';
    return first[0].toUpperCase() + first.substring(1).toLowerCase();
  }
}
