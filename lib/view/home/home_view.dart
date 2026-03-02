import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/controller/home/home_controller.dart';

import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/widgets/initial_loading_bottomsheet.dart';
import 'package:waiver_user/view/home/widgets/review_bottom_sheet.dart';
import 'package:waiver_user/view/left_menu/left_menu_view.dart';

import 'widgets/driver_arrived_bottom_sheet.dart';
import 'widgets/going_to_destination_bottom_sheet.dart';
import 'widgets/home_appbar.dart';
import 'widgets/making_payment_bottom_sheet.dart';
import 'widgets/reached_destination_bottom_sheet.dart';
import 'widgets/search_destination_bottom_sheet.dart';
import 'widgets/waiting_for_driver_bottom_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<State<StatefulWidget>> _bottomSheetKey = GlobalKey<State<StatefulWidget>>();

    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          HomeController homeController = Get.find<HomeController>();

          if (homeController.passengerState.value == PassengerState.idle ||
              homeController.passengerState.value == PassengerState.review ||
              homeController.passengerState.value == PassengerState.makingPayment ||
              homeController.passengerState.value == PassengerState.reachedDestination) {
            if (homeController.passengerState.value == PassengerState.review) {
              homeController.passengerState.value = PassengerState.idle;
            } else if (homeController.passengerState.value == PassengerState.idle) {
              homeController.choosingLcFromMap.value
                  ? {
                      homeController.choosingLcFromMap.value = false,
                      Get.toNamed(AppRoutes.getSelectLocations(), arguments: {'fromFav': false}),
                    }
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
        child: Scaffold(
          extendBodyBehindAppBar: true,
          extendBody: false,
          appBar: HomePageAppBar(),
          bottomSheet: Obx(() {
            HomeController controller = Get.find<HomeController>();

            Widget sheet;

            switch (controller.passengerState.value) {
              case PassengerState.idle:
                sheet = controller.isLoading.value ? LoadingBottomSheet() : SearchDestination();
                break;
              case PassengerState.waitingForDriver:
                sheet = WaitingForDriverBottomSheet();
                break;
              case PassengerState.driverArrived:
                sheet = DriverArrivedBottomSheet();
                break;
              case PassengerState.goingToDestination:
                sheet = GoingToDestinationBottomSheet();
                break;
              case PassengerState.reachedDestination:
                sheet = ReachedDestinationBottomSheet();
                break;
              case PassengerState.makingPayment:
                sheet = MakingPaymentBottomSheet();
                break;
              case PassengerState.review:
                sheet = ReviewBottomSheet();
                break;
              case PassengerState.loading:
                sheet = LoadingBottomSheet();
                break;
            }
            return controller.passengerState.value == PassengerState.review
                ? ReviewBottomSheet()
                : MeasureSize(
                    key: _bottomSheetKey,
                    onChange: (size) {
                      if (size != null && controller.mapBottomPadding.value != size.height) {
                        controller.mapBottomPadding.value = size.height;
                      }
                    },
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: Padding(
                        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                        child: sheet,
                      ),
                    ),
                  );
          }),
          drawer: const LeftMenu(),
          body: SafeArea(
            bottom: true,
            top: false,
            child: GetX<HomeController>(builder: (controller) {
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
                        icon: controller.vehicleIcon ?? BitmapDescriptor.defaultMarker,
                        position: LatLng(
                          controller.animatedDriverPosition.value?.latitude ?? 0,
                          controller.animatedDriverPosition.value?.longitude ?? 0,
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
                            controller.destinationLocation.value?.latitude.value ?? 0.0,
                            controller.destinationLocation.value?.longitude.value ?? 0.0,
                          ),
                          anchor: const Offset(0.5, 0.72)),
                      Marker(
                          markerId: const MarkerId("Driver"),
                          icon: controller.vehicleIcon ?? BitmapDescriptor.defaultMarker,
                          position: LatLng(
                            controller.animatedPickupPosition.value?.latitude ??
                                controller.pickUpLocation.value?.latitude.value ??
                                0.0,
                            controller.animatedPickupPosition.value?.longitude ??
                                controller.pickUpLocation.value?.longitude.value ??
                                0.0,
                          ),
                          anchor: const Offset(0.5, 0.9)),
                    ]);
                    break;

                  default:
                    if (controller.choosingLcFromMap.value) {
                      dynamic position = controller.isPickupLoc.value
                          ? controller.pickUpLocation.value
                          : controller.destinationLocation.value;
                      final id = controller.isPickupLoc.value ? "pick_location" : "destination_location";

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
                          anchor: const Offset(0.5, 0.5),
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
                padding: EdgeInsets.only(
                  bottom: controller.mapBottomPadding.value,
                  top: kToolbarHeight + MediaQuery.paddingOf(context).top,
                ),
                buildingsEnabled: true,
                compassEnabled: false,
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                onCameraMove: controller.onCameraMove,
                onCameraIdle: controller.onCameraIdle,
                style: Get.isDarkMode ? AppConstants.darkMapStyle : AppConstants.lightMapStyle,
                markers: _buildMarkers(),
                initialCameraPosition: const CameraPosition(
                  target: LatLng(9.9816, 76.2999),
                  zoom: 15,
                ),
                onMapCreated: controller.onMapCreate,
                polylines: controller.polyline.value != null ? {controller.polyline.value!} : {},
              );
            }),
          ),
        ));
  }
}

class MeasureSize extends StatefulWidget {
  final Widget child;
  final ValueChanged<Size?> onChange;

  const MeasureSize({super.key, required this.onChange, required this.child});

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  Size? oldSize;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = context.size;
      if (size != oldSize) {
        oldSize = size;
        widget.onChange(size);
      }
    });
    return widget.child;
  }
}
