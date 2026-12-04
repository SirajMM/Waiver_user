import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/main.dart';

/// State for the idle home bottom sheet: greeting name and the
/// "Offers for you" banners (section A of the app-banners API).
///
/// Kept separate from HomeController so ride logic stays untouched.
/// Failures are silent by design: the offers row simply hides.
class HomeOffersController extends GetxController {
  static const Duration _timeout = Duration(seconds: 15);

  final RxList<AppBanner> banners = <AppBanner>[].obs;
  final RxBool isBannersLoading = false.obs;
  final RxInt currentBannerIndex = 0.obs;
  final RxString firstName = ''.obs;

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
      final location = AppConstants.locationData;
      final query = <String, String>{'section': AppBannerSection.a.code};
      if (location?.latitude != null && location?.longitude != null) {
        query['lat'] = location!.latitude!.toStringAsFixed(6);
        query['long'] = location.longitude!.toStringAsFixed(6);
      }
      final response = await ApiServices.getAppBanners(queryParameters: query).timeout(_timeout);
      banners.assignAll(response.data.sectionA);
      currentBannerIndex.value = 0;
    } catch (e, s) {
      log('App banners load failed', error: e.runtimeType, stackTrace: s);
    } finally {
      isBannersLoading.value = false;
    }
  }

  /// "ANSWIF KHAN" → "Answif". Names are stored upper-case by the backend.
  static String formatFirstName(String? fullName) {
    final first = (fullName ?? '').trim().split(RegExp(r'\s+')).first;
    if (first.isEmpty) return '';
    return first[0].toUpperCase() + first.substring(1).toLowerCase();
  }
}
