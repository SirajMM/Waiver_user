import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/left_menu/left_menu_view.dart';

import '../../backend/model/home/home_model.dart';
import '../../backend/model/ride_option/ride_options_model.dart';
import 'widgets/driver_arrived_bottom_sheet.dart';
import 'widgets/going_to_destination_bottom_sheet.dart';
import 'widgets/home_appbar.dart';
import 'widgets/making_payment_bottom_sheet.dart';
import 'widgets/reached_destination_bottom_sheet.dart';
import 'widgets/search_destination_bottom_sheet.dart';
import 'widgets/waiting_for_driver_bottom_sheet.dart';

HomeController homeController = Get.find();

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (value) {
        print(homeController.passengerState.value);
        if (homeController.passengerState.value == PassengerState.idle) {
          exit(0);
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
                appBar: HomePageAppBar(),
                bottomSheet: GetX<HomeController>(builder: (controller) {
                  switch (controller.passengerState.value) {
                    case PassengerState.idle:
                      return SearchDestination();
                    // return MakingPaymentBottomSheet();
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
                    case PassengerState.loading:
                      return LoadingBottomSheet();
                  }
                }),
                drawer: const LeftMenu(),
                body: GetX<HomeController>(builder: (controller) {
                  return GoogleMap(
                    // scrollGesturesEnabled: false,
                    onCameraMove: controller.onCameraMove,
                    onCameraIdle: () async => controller.pickUpLocation?.name
                        .value = await controller.getLocationDetails(),
                    style: Get.isDarkMode
                        ? AppConstants.darkMapStyle
                        : AppConstants.lightMapStyle,
                    // mapType: MapType.terrain,
                    markers: controller.driverPostion.value != null
                        ? {
                            Marker(
                              markerId: const MarkerId("pickUp"),
                              icon: homeController.customIcon ??
                                  BitmapDescriptor.defaultMarker,
                              position: LatLng(
                                controller.pickUpLocation?.latitude.value ?? 0,
                                controller.pickUpLocation?.longitude.value ?? 0,
                              ),
                              anchor: Offset(0.5, 0.5),
                            ),
                            Marker(
                              markerId: const MarkerId("destination"),
                              icon: homeController.destinationPositionIcon ??
                                  BitmapDescriptor.defaultMarker,
                              position: LatLng(
                                controller
                                        .destinationLocation?.latitude.value ??
                                    0,
                                controller
                                        .destinationLocation?.longitude.value ??
                                    0,
                              ),
                              anchor: Offset(0.5, 0.5),
                            ),
                            Marker(
                              markerId: const MarkerId("Driver"),
                              icon: homeController.customIcon ??
                                  BitmapDescriptor.defaultMarker,
                              position: LatLng(
                                controller.driverPostion.value?.latitude ?? 0,
                                controller.driverPostion.value?.longitude ?? 0,
                              ),
                              anchor: Offset(0.5, 0.5),
                            ),
                          }
                        : {
                            Marker(
                                markerId: const MarkerId("1"),
                                icon: homeController.customIcon ??
                                    BitmapDescriptor.defaultMarker,
                                position: LatLng(
                                  controller.pickUpLocation?.latitude.value ??
                                      0,
                                  controller.pickUpLocation?.longitude.value ??
                                      0,
                                )),
                          },
                    initialCameraPosition: CameraPosition(
                      target: LatLng(
                        controller.pickUpLocation?.latitude.value ?? 0,
                        controller.pickUpLocation?.longitude.value ?? 0,
                      ),
                      zoom: controller.cameraZoom.value,
                    ),
                    onMapCreated:
                        (GoogleMapController googleMapController) async {
                      controller.googleMapController = googleMapController;
                      await controller.onMapCreate();
                    },
                    polylines: controller.polyline.value != null
                        ? {controller.polyline.value!}
                        : {},
                  );
                }),
              );
      }),
    );
  }
}

class LoadingBottomSheet extends StatelessWidget {
  const LoadingBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      child: ListView(
        shrinkWrap: true,
        children: [
          LoadingBarsAnimation(
            height: 300.sp,
          )
        ],
      ),
    );
  }
}

class InvoiceListingItem extends StatelessWidget {
  final String text;
  final String? amount;

  InvoiceListingItem({
    super.key,
    required this.text,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(
        text,
        style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
      ),
      Text(
        "₹ ${amount ?? "0.0"}",
        style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
      )
    ]);
  }
}

class TipWidget extends StatelessWidget {
  final String amount;

  TipWidget({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => homeController.selectedTipMoney.value = amount,
      child: GetX<HomeController>(builder: (controller) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 10.sp),
          margin: EdgeInsets.symmetric(horizontal: 5.sp),
          decoration: BoxDecoration(
              color: homeController.selectedTipMoney.value == amount
                  ? AppColors.yellow230
                  : AppColors.grey249,
              borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: Text("${amount != "Custom" ? "₹" : ""} $amount"),
          ),
        );
      }),
    );
  }
}

class DropSuggestionWidget extends StatelessWidget {
  final DropSuggestionModel item;

  DropSuggestionWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Image.asset(
            AppIcons.locationPin,
            height: 20.sp,
          ),
          SizedBox(width: 14.sp),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.dropLocation,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
              ),
              SizedBox(
                child: Text(
                  item.dropAddress,
                  style:
                      TextStyle(fontWeight: FontWeight.w400, fontSize: 12.sp),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class OrderConfirmPopUp extends StatelessWidget {
  const OrderConfirmPopUp({super.key, required this.tripType});

  final String tripType;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        width: Get.width,
        padding: EdgeInsets.all(10.sp),
        margin: EdgeInsets.all(10.sp),
        decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.circular(10.sp),
        ),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 15.sp),
          shrinkWrap: true,
          children: [
            Image.asset(AppImages.searchDriverBg),

            LinearProgressIndicator(
              borderRadius: BorderRadius.circular(5.sp),
              minHeight: 10.sp,
              color: AppColors.yellow230,
              backgroundColor: AppColors.black,
            ),
            SizedBox(
              height: 24.sp,
            ),
            Text(
              "Please hold! we are searching for nearby ${tripType == DriverTypes.chauffeur ? 'Chauffeur' : 'Driver'} for you",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: 14.sp,
            ),
            SolidButton(
              text: "Cancel Ride",
              onTap: () => Get.toNamed(AppRoutes.getTripHelp()),
            ),

            // const HelpButton(),
          ],
        ),
      ),
    );
  }
}

class Recenter extends StatelessWidget {
  const Recenter({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<HomeController>(
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            controller.recenterLoading.value
                ? TooltipContainer()
                : SizedBox.shrink(),
            GestureDetector(
              onTap: controller.recenter,
              child: Container(
                  padding: EdgeInsets.all(5.sp),
                  margin: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.theme.primaryColor,
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.black.withValues(alpha: .1),
                          offset: Offset(3, 3),
                          blurRadius: 5,
                          spreadRadius: 5)
                    ],
                  ),
                  child: controller.recenterLoading.value
                      ? CupertinoActivityIndicator(radius: 12)
                      : Icon(Icons.location_searching)),
            )
          ],
        );
      },
    );
  }
}

class CashWidget extends StatelessWidget {
  const CashWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 24.sp, right: 24.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          homeController.paymentType.value == "CSH"
              ? Image.asset(
                  AppIcons.cashYellowIcon,
                  height: 30.sp,
                )
              : SizedBox(height: 30.sp, child: Icon(Icons.payment)),
          SizedBox(
            width: 12.sp,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                return Text(
                  homeController.paymentType.value == "CSH"
                      ? "Cash"
                      : "Online Payment",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                );
              }),
              Text(
                "Change your payment method",
                style: TextStyle(fontSize: 12.sp),
              ),
            ],
          ),
          const Spacer(),
          SvgPicture.asset(AppIcons.arrowRight),
        ],
      ),
    );
  }
}

class PaymentMethodBottomSheet extends StatelessWidget {
  const PaymentMethodBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      child: GetX<HomeController>(builder: (controller) {
        return controller.isRideOptionsLoading.value
            ? LoadingBarsAnimation()
            : ListView(
                padding:
                    EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
                shrinkWrap: true,
                children: [
                  Row(
                    children: [
                      BackArrow(
                        onTap: () => Get.back(),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.sp),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: homeController.paymentOption
                        .map(
                          (paymentOption) => PaymentOptionsListingContainer(
                            paymentOption: paymentOption,
                          ),
                        )
                        .toList(),
                  ),
                  SizedBox(
                    height: 20.sp,
                  ),
                ],
              );
      }),
    );
  }
}

class TripTypeBottomSheet extends StatelessWidget {
  const TripTypeBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      child: GetX<RideOptionsController>(builder: (controller) {
        return controller.isRideOptionsLoading.value
            ? LoadingBarsAnimation(height: 160.h)
            : Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        BackArrow(
                          onTap: Get.back,
                        ),
                      ],
                    ),
                    SizedBox(height: 20.sp),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: controller.tripTypes
                          .map(
                            (tripType) => TripTypeListingContainer(
                              tripType: tripType,
                            ),
                          )
                          .toList(),
                    ),
                    SizedBox(
                      height: 20.sp,
                    ),
                  ],
                ),
              );
      }),
    );
  }
}

class PaymentOptionsListingContainer extends StatelessWidget {
  final PaymentMethodData paymentOption;

  const PaymentOptionsListingContainer({
    super.key,
    required this.paymentOption,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: () {
      if (paymentOption.name == "Cash") {
        homeController.paymentType.value = "CSH";
        // box.write(BoxKeys.paymentMethod, "CSH");
      } else {
        homeController.paymentType.value = "ONL";
        // box.write(BoxKeys.paymentMethod, "ONL");
      }
      print(homeController.paymentType.value);
      homeController.selectedPaymentMethod.value = paymentOption;
      homeController.changePaymentMethod();
    }, child: GetX<HomeController>(builder: (controller) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.sp),
        padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
        decoration: BoxDecoration(
          color: homeController.selectedPaymentMethod.value == paymentOption
              ? AppColors.yellow230
              : context.theme.primaryColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.grey155),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 43.sp,
              child: paymentOption.name == "Cash"
                  ? Icon(
                      Icons.currency_rupee,
                      color: homeController.selectedPaymentMethod.value ==
                              paymentOption
                          ? Colors.black
                          : null,
                    )
                  : Icon(
                      Icons.credit_card,
                    ),
            ),
            const SizedBox(width: 13),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paymentOption.name ?? "",
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: context.theme.textTheme.bodyLarge?.color),
                ),
                Text(
                  paymentOption.subtext ?? "",
                  style: const TextStyle(fontSize: 12),
                )
              ],
            ),
            const Spacer(),
          ],
        ),
      );
    }));
  }
}

class TripTypeListingContainer extends StatelessWidget {
  final TripTypeModel tripType;

  const TripTypeListingContainer({
    super.key,
    required this.tripType,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final RideOptionsController controller = Get.find();
        controller.tripType.value = tripType.code;

        controller.getRideOptions();
      },
      child: GetX<RideOptionsController>(
        builder: (controller) {
          return Container(
            margin: EdgeInsets.only(bottom: 20.sp),
            width: 160.w,
            height: 55.h,
            padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
            decoration: BoxDecoration(
              color: controller.tripType.value == tripType.code
                  ? AppColors.yellow230
                  : context.theme.primaryColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: controller.tripType.value == tripType.code
                      ? AppColors.black
                      : context.theme.dividerColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                    width: 43.sp,
                    child: Image.asset(
                      tripType.image,
                      color: controller.tripType.value == tripType.code
                          ? AppColors.black
                          : context.theme.iconTheme.color,
                      height: 37,
                      fit: BoxFit.contain,
                    )),
                const SizedBox(width: 13),
                Text(
                  tripType.text,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: controller.tripType.value == tripType.code
                          ? AppColors.black
                          : context.theme.textTheme.bodyLarge?.color),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class TooltipContainer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.yellow230,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 6,
                offset: Offset(2, 2),
              ),
            ],
          ),
          child: Text(
            'Fetching current location',
            style: TextStyle(color: AppColors.grey93),
          ),
        ),
        CustomPaint(
          size: Size(10, 20), // Triangle size
          painter: RightTrianglePainter(),
        ),
      ],
    );
  }
}

class RightTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()..color = Colors.black54;
    final trianglePaint = Paint()..color = AppColors.yellow230;

    final shadowPath = Path()
      ..moveTo(1, 1)
      ..lineTo(size.width + 3, size.height / 2 + 2)
      ..lineTo(1, size.height + 2)
      ..close();

    final trianglePath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(shadowPath, shadowPaint);
    canvas.drawPath(trianglePath, trianglePaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
