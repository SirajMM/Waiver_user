import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/home/home_model.dart';
import 'package:waiver_user/backend/model/trip_help/trip_help_model.dart';
import 'package:waiver_user/backend/parser/trip_help/trip_help_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';

import '../../core/widgets/ride_cancelled_dialog.dart';

class TripHelpController extends GetxController implements GetxService {
  final TripHelpParser parser;
  TripHelpController({required this.parser});

  RxList<TripCancelData> tripCancelData = <TripCancelData>[].obs;
  Rx<int?> selectedValue = Rx<int?>(null);
  String? selectedId;

  @override
  void onInit() {
    super.onInit();
    getTripCancelReasons();
  }

  getTripCancelReasons() async {
    try {
      TripCancelResponseModel response = await ApiServices.getRideCancelReasons();
      tripCancelData.value = response.data ?? [];
    } catch (e) {
      AppConstants.showToast(message: 'Something went wrong');
    }
  }

  Future<void> cancelRide() async {
    try {
      final HomeController homeController = Get.find();
      String? rideId = box.read(BoxKeys.rideId) ?? "";

      if (selectedValue.value != null) {
        CancelRideModel response = await ApiServices.cancelRide(body: {
          "ride_id": rideId,
          "cancel_id": selectedId,
        });
        if (response.status == 200) {
          box.remove(BoxKeys.rideId);
          box.remove(BoxKeys.driverId);
          selectedValue.value = null;
          selectedId = null;
          homeController.passengerState.value = PassengerState.idle;
          homeController.cancelTimer();
          homeController.destinationLocation.value = null;
          homeController.driverPostion.value = null;
          homeController.polyline.value = null;

          Get.until((route) => route.settings.name == AppRoutes.getHome());
          if (Get.isBottomSheetOpen ?? false) {
            Get.back();
          }

          await Get.dialog(RideCancelledDialog());
        }
      } else {
        AppConstants.showToast(message: 'Select reason to cancel ride');
      }
    } catch (e) {
      AppConstants.showToast(message: 'Something went wrong');
    }
  }
}
