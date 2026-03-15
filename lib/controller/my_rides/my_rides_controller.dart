import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/my_rides/my_rides_model.dart';
import 'package:waiver_user/backend/parser/my_rides/my_rides_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';

import '../../backend/api/endpoints/urls.dart';
import '../../backend/model/scheduled_rides/scheduled_ride_model.dart';

class MyRidesController extends GetxController with GetSingleTickerProviderStateMixin {
  final MyRidesParser parser;
  MyRidesController({required this.parser});
  late TabController tabController;
  late ScrollController scrollController;

  final RxInt selectedTabIndex = 0.obs;
  RxList<Result> ridesData = <Result>[].obs;
  RxList<ScheduledRideData> scheduledRides = <ScheduledRideData>[].obs;
  RxMap<String, dynamic> scheduledStatus = <String, dynamic>{}.obs;
  RxBool isLoading = false.obs;
  RxBool isScheduledLoading = false.obs;
  RxBool isError = false.obs;
  RxBool isScheduledError = false.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    scrollController = ScrollController();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      selectedTabIndex.value = tabController.index;
    });
    isError.value = false;
    isScheduledError.value = false;

    await Future.wait([
      getScheduledRides(),
      getRides(),
    ]);

    // scrollController.addListener(() {
    //   if (scrollController.position.maxScrollExtent == scrollController.position.pixels) {
    //     getRides(disableLoader: true);
    //   }
    // });

    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200 &&
          !isLoading.value) {
        getRides(disableLoader: true);
      }
    });
  }

  @override
  void onClose() {
    tabController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  int total = 0;
  String? _nextUrl = AppUrls.getUri(AppUrls.rides).toString();
  Future<void> getRides({bool disableLoader = false}) async {
    if (_nextUrl == null || isLoading.value) return;

    try {
      if (!disableLoader) {
        ridesData.clear();
      }
      isLoading.value = true;
      GetRidesResponseModel response = await ApiServices.getRides(url: _nextUrl ?? '');
      if (response.status == 200) {
        ridesData.addAll(response.data?.results ?? []);
        _nextUrl = response.data?.next;
        total = response.data?.count ?? 0;
      } else {
        isError.value = true;
      }
    } catch (e, s) {
      isError.value = true;
      AppConstants.handleError(e, s: s);
    } finally {
      if (!disableLoader) isLoading.value = false;
    }
  }

  Future<void> getScheduledRides({bool disableLoader = false}) async {
    try {
      scheduledRides.clear();
      isScheduledLoading.value = true;
      final response = await ApiServices.getScheduledRides();
      if (response.status == 200) {
        scheduledRides.value = response.data ?? [];
      } else {
        isScheduledError.value = true;
      }
    } catch (e, s) {
      isScheduledError.value = true;
      AppConstants.handleError(e, s: s);
    } finally {
      scheduledRides.refresh();
      isScheduledLoading.value = false;
      // if (!disableLoader) isLoading.value = false;
    }
  }

  Future<void> cancelScheduledRide({required ScheduledRideData data}) async {
    try {
      data.isLoading.value = true;
      final response = await ApiServices.cancelScheduledRide(id: data.id ?? '');
      if (response.statusCode == 200) {
        AppConstants.showToast(message: 'Ride Cancelled', isSuccess: true);
        data.rideStatus!.value = 'CRSD';
      } else {
        AppConstants.showToast(message: 'Something went wrong');
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      data.isLoading.value = false;
    }
  }

  Future<void> addAndRemoveFavorite(Result item, bool isFavDriver) async {
    item.isFaveIconLoading?.value = true;

    try {
      final apiCall = isFavDriver
          ? ApiServices.removeFavoriteDriver(body: {"driver": item.driverId ?? ''})
          : ApiServices.addFavoriteDriver(body: {"driver": item.driverId ?? ''});

      final response = await apiCall;

      if (response.status == 200) {
        final newFavStatus = !isFavDriver;

        for (var e in ridesData) {
          if (e.driverId == item.driverId) {
            e.isFavDriver?.value = newFavStatus;
          }
        }

        AppConstants.showToast(
            message: newFavStatus
                ? '${item.driver} added as favorite'
                : '${item.driver} removed from favorite',
            isSuccess: newFavStatus);
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      item.isFaveIconLoading?.value = false;
    }
  }

  Future<void> launchGoogleMapsRoute({
    required String startLat,
    required String startLng,
    required String endLat,
    required String endLng,
  }) async {
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=$startLat,$startLng'
      '&destination=$endLat,$endLng'
      '&travelmode=driving',
    );

    final Uri googleMapsAppUrl = Uri.parse(
      'google.navigation:q=$endLat,$endLng'
      '&origin=$startLat,$startLng'
      '&mode=d',
    );

    if (await canLaunchUrl(googleMapsAppUrl)) {
      await launchUrl(googleMapsAppUrl);
    } else if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Could not open Google Maps',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
