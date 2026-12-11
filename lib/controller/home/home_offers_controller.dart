import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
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

  /// How long the home banners wait for a first location fix before loading
  /// without one, so a slow or failed GPS fix never leaves the row empty.
  static const Duration locationWaitLimit = Duration(seconds: 10);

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

  /// Fires the location-less fallback load when no fix arrives in time.
  Timer? _locationWaitTimer;

  /// Whether the home banners were requested with a location fix.
  bool _homeBannersLocated = false;

  /// A fix arrived while a location-less load was in flight: reload after it.
  bool _reloadWithLocation = false;

  @override
  void onInit() {
    super.onInit();
    firstName.value = formatFirstName(box.read(BoxKeys.userName)?.toString());
    loadGreetingName();
    loadBannersWhenLocated();
  }

  @override
  void onClose() {
    _locationWaitTimer?.cancel();
    super.onClose();
  }

  /// Loads the home banners now if a location fix exists; otherwise waits for
  /// [onLocationAvailable], or loads without a location after
  /// [locationWaitLimit]. On a first launch there is no stored fix, and a
  /// request without `lat`/`long` would return the wrong city's banners.
  @visibleForTesting
  void loadBannersWhenLocated() {
    if (_hasFix(currentLocation())) {
      onLocationAvailable();
      return;
    }
    _locationWaitTimer?.cancel();
    _locationWaitTimer = Timer(locationWaitLimit, () {
      if (_homeBannersLocated) return;
      log('No location fix in time; loading home banners without one');
      loadBanners();
    });
  }

  /// Called when a fresh location fix is saved (by HomeController). Loads the
  /// home banners with it once; later fixes do nothing, so cards never change
  /// while the user is looking at them. Cheap to call on every fix.
  void onLocationAvailable() {
    if (_homeBannersLocated || !_hasFix(currentLocation())) return;
    _homeBannersLocated = true;
    _locationWaitTimer?.cancel();
    if (isBannersLoading.value) {
      _reloadWithLocation = true; // the fallback load is in flight
    } else {
      loadBanners();
    }
  }

  /// The last known location fix. Tests override this.
  @protected
  @visibleForTesting
  LocationData? currentLocation() => AppConstants.locationData;

  static bool _hasFix(LocationData? location) =>
      location?.latitude != null && location?.longitude != null;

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
    if (_reloadWithLocation) {
      _reloadWithLocation = false;
      await loadBanners();
    }
  }

  /// Loads the ride sheet banners (section B) for [rideId], once per ride.
  ///
  /// Uses the ride's drop point ([dropLat], [dropLong]), so the offers are
  /// for where the user is going. When the ride has no drop coordinates it
  /// falls back to the user's current position. Calling it again for the
  /// same ride does nothing, so the cards never change mid-ride; a new ride
  /// id clears the old banners and fetches again. After a failure the next
  /// call for the same ride retries. A response that arrives after another
  /// ride has started is dropped.
  Future<void> loadRideBanners(String rideId, {double? dropLat, double? dropLong}) async {
    if (rideId.isEmpty || rideId == _rideBannersFor) return;
    _rideBannersFor = rideId;
    rideBanners.clear();
    currentRideBannerIndex.value = 0;
    isRideBannersLoading.value = true;
    try {
      final query = dropLat != null && dropLong != null
          ? _query(dropLat, dropLong)
          : _currentLocationQuery();
      final response = await fetchBanners(AppBannerSection.b, query);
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
  Future<AppBannersResponseModel> fetchBanners(AppBannerSection section, Map<String, String> query) =>
      ApiServices.getAppBanners(section: section, queryParameters: query).timeout(_timeout);

  /// `lat`/`long` of the last location fix, or empty when there is none.
  Map<String, String> _currentLocationQuery() {
    final location = currentLocation();
    if (!_hasFix(location)) return {};
    return _query(location!.latitude!, location.longitude!);
  }

  /// The `lat`/`long` query the banner API expects (6 decimals, about 10 cm).
  static Map<String, String> _query(double lat, double long) => {
    'lat': lat.toStringAsFixed(6),
    'long': long.toStringAsFixed(6),
  };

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
