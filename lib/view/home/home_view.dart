import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/controller/home/home_controller.dart';

import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/widgets/review_bottom_sheet.dart';
import 'package:waiver_user/view/left_menu/left_menu_view.dart';

import 'widgets/driver_arrived_bottom_sheet.dart';
import 'widgets/going_to_destination_bottom_sheet.dart';
import 'widgets/home_appbar.dart';
import 'widgets/loading_bottom_sheet.dart';
import 'widgets/making_payment_bottom_sheet.dart';
import 'widgets/reached_destination_bottom_sheet.dart';
import 'widgets/search_destination_bottom_sheet.dart';
import 'widgets/waiting_for_driver_bottom_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        HomeController homeController = Get.find();

        if (homeController.passengerState.value == PassengerState.idle ||
            homeController.passengerState.value == PassengerState.review ||
            homeController.passengerState.value == PassengerState.makingPayment ||
            homeController.passengerState.value == PassengerState.reachedDestination) {
          if (homeController.passengerState.value == PassengerState.review) {
            homeController.passengerState.value = PassengerState.idle;
          } else if (homeController.passengerState.value == PassengerState.idle) {
            homeController.choosingLcFromMap.value
                ? homeController.choosingLcFromMap.value = false
                : SystemNavigator.pop();
          }
        } else {
          Get.defaultDialog(
              middleText: " Your can't exit the app with active order, "
                  "Are you sure you want to cancel this order ?",
              confirm: YellowButton(
                text: "Yes",
                width: 100.sp,
                onTap: () => Get.toNamed(AppRoutes.getTripHelp()),
              ),
              cancel: BlackButton(
                width: 100.sp,
                text: "No",
                onTap: Get.back,
              ));
        }
      },
      child: GetX<HomeController>(builder: (controller) {
        return controller.isLoading.value
            ? LoadingBarsAnimation()
            : Scaffold(
                extendBodyBehindAppBar: true,
                extendBody: false,
                appBar: HomePageAppBar(),
                bottomSheet: Obx(() {
                  switch (controller.passengerState.value) {
                    case PassengerState.idle:
                      return SearchDestination();
                    case PassengerState.waitingForDriver:
                      return WaitingForDriverBottomSheet();
                    case PassengerState.driverArrived:
                      return DriverArrivedBottomSheet();
                    case PassengerState.goingToDestination:
                      return GoingToDestinationBottomSheet();
                    case PassengerState.reachedDestination:
                      return ReachedDestinationBottomSheet();
                    case PassengerState.makingPayment:
                      return MakingPaymentBottomSheet();
                    case PassengerState.review:
                      return ReviewBottomSheet();
                    case PassengerState.loading:
                      return LoadingBottomSheet();
                  }
                }),
                drawer: const LeftMenu(),
                body: GetX<HomeController>(builder: (controller) {
                  Set<Marker> _buildMarkers() {
                    final markers = <Marker>{};

                    switch (controller.passengerState.value) {
                      case PassengerState.waitingForDriver:
                        markers.addAll([
                          Marker(
                            markerId: const MarkerId("pickUp"),
                            icon: controller.customIcon ?? BitmapDescriptor.defaultMarker,
                            position: LatLng(
                              controller.pickUpLocation.value?.latitude.value ?? 0,
                              controller.pickUpLocation.value?.longitude.value ?? 0,
                            ),
                            anchor: const Offset(0.5, 0.5),
                          ),
                          Marker(
                            markerId: const MarkerId("Driver"),
                            icon: controller.customIcon ?? BitmapDescriptor.defaultMarker,
                            position: LatLng(
                              controller.driverPostion.value?.latitude ?? 0,
                              controller.driverPostion.value?.longitude ?? 0,
                            ),
                            anchor: const Offset(0.5, 0.5),
                          ),
                        ]);
                        break;

                      case PassengerState.goingToDestination:
                        markers.addAll([
                          Marker(
                            markerId: const MarkerId("destination"),
                            icon: controller.destinationPositionIcon ?? BitmapDescriptor.defaultMarker,
                            position: LatLng(
                              controller.destinationLocation?.latitude.value ?? 0,
                              controller.destinationLocation?.longitude.value ?? 0,
                            ),
                            anchor: const Offset(0.5, 0.5),
                          ),
                          Marker(
                            markerId: const MarkerId("Driver"),
                            icon: controller.customIcon ?? BitmapDescriptor.defaultMarker,
                            position: LatLng(
                              controller.pickUpLocation.value?.latitude.value ?? 0,
                              controller.pickUpLocation.value?.longitude.value ?? 0,
                            ),
                            anchor: const Offset(0.5, 0.5),
                          ),
                        ]);
                        break;

                      default:
                        if (controller.choosingLcFromMap.value) {
                          dynamic position = controller.isPickupLoc.value
                              ? controller.pickUpLocation.value
                              : controller.destinationLocation;
                          final id =
                              controller.isPickupLoc.value ? "pick_location" : "destination_location";

                          markers.add(
                            Marker(
                              markerId: MarkerId(id),
                              icon: controller.chooseLocIcon!,
                              position: LatLng(
                                position?.latitude.value ?? 0,
                                position?.longitude.value ?? 0,
                              ),
                            ),
                          );
                        } else if (controller.pickUpLocation.value?.latitude != null) {
                          markers.add(
                            Marker(
                              markerId: const MarkerId("current"),
                              icon: controller.customIcon ?? BitmapDescriptor.defaultMarker,
                              position: LatLng(
                                controller.pickUpLocation.value!.latitude.value,
                                controller.pickUpLocation.value!.longitude.value,
                              ),
                            ),
                          );
                        }
                    }

                    return markers;
                  }

                  return GoogleMap(
                    onCameraMove: controller.onCameraMove,
                    onCameraIdle: controller.onCameraIdle,
                    style: Get.isDarkMode ? AppConstants.darkMapStyle : AppConstants.lightMapStyle,
                    markers: _buildMarkers(),
                    initialCameraPosition: const CameraPosition(
                      target: LatLng(9.9816, 76.2999),
                      zoom: 15,
                    ),
                    onMapCreated: (GoogleMapController mapController) async {
                      controller.googleMapController = mapController;
                      await controller.onMapCreate();
                    },
                    polylines: controller.polyline.value != null ? {controller.polyline.value!} : {},
                  );
                }),
              );
      }),
    );
  }
}
