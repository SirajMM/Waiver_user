import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/left_menu/left_menu_view.dart';

import '../../backend/model/home/home_model.dart';
import '../../backend/model/ride_option/ride_options_model.dart';
import 'widgets/home_appbar.dart';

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
                    onCameraMove: (CameraPosition position) {
                      controller.cameraZoom.value = position.zoom;
                      if (controller.passengerState.value ==
                          PassengerState.idle) {
                        controller.pickUpLocation?.longitude.value =
                            position.target.longitude;
                        controller.pickUpLocation?.latitude.value =
                            position.target.latitude;
                      }
                    },
                    onCameraIdle: () async => controller.pickUpLocation?.name
                        .value = await controller.getLocationDetails(),
                    mapType: MapType.terrain,
                    markers: controller.driverPostion.value != null
                        ? {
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
                            Marker(
                                markerId: const MarkerId("1"),
                                icon: homeController.customIcon ??
                                    BitmapDescriptor.defaultMarker,
                                position: LatLng(
                                  controller.driverPostion.value?.latitude ?? 0,
                                  controller.driverPostion.value?.longitude ??
                                      0,
                                )),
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

class WaitingForDriverBottomSheet extends StatelessWidget {
  const WaitingForDriverBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    print(homeController.driverName);
    print("homeController.driverName");
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                "Your ${homeController.tripType} will be arriving soon",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: 15.sp,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: homeController.driverName ?? "",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                    WidgetSpan(
                        child: Icon(
                      Icons.star,
                      color: AppColors.yellow230,
                    )),
                    TextSpan(
                        text: "  ${homeController.rating ?? 0} ",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                  ])),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeController.makePhoneCall();
                        },
                        child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone)),
                      ),
                      SizedBox(
                        width: 15.sp,
                      ),
                      // CircleWithIcon(
                      //     height: 40.sp,
                      //     padding: EdgeInsets.all(5.sp),
                      //     child: Icon(Icons.message),
                      //     color: AppColors.yellow230),
                    ],
                  ),
                ],
              ),
              Text("${homeController.tripType}"),
              SizedBox(
                height: 20.sp,
              ),
              Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color: Get.theme.indicatorColor.withOpacity(.5))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SvgPicture.asset(
                          AppIcons.pinLocationIcon,
                          height: 30.sp,
                        ),
                        SvgPicture.asset(AppIcons.mapLine),
                        SvgPicture.asset(
                          AppIcons.currentLocationIcon,
                          height: 30.sp,
                        )
                      ],
                    ),
                    SizedBox(
                      width: 280.sp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            homeController.startLocation ?? "",
                            textAlign: TextAlign.start,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Container(
                              width: 250.sp,
                              margin: EdgeInsets.symmetric(vertical: 14.sp),
                              height: 1.sp,
                              color: Get.theme.indicatorColor.withOpacity(.5)),
                          Text(homeController.endLocation ?? "",
                              overflow: TextOverflow.ellipsis, maxLines: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  YellowButton(
                    onTap: () {
                      Get.toNamed(AppRoutes.tripHelp);
                    },
                    text: "Help",
                    width: 220.sp,
                  ),
                  SizedBox(
                    width: 20.sp,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "Estimated price\n",
                        style: TextStyle(
                            fontSize: 12.sp,
                            color: Get.theme.indicatorColor.withOpacity(.5))),
                    TextSpan(
                        text: "₹ ${homeController.amount ?? ""} ",
                        style:
                            TextStyle(fontSize: 18.sp, color: AppColors.black))
                  ])),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}

class DriverArrivedBottomSheet extends StatelessWidget {
  const DriverArrivedBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 190.sp,
                    child: Text(
                      "Your ride otp is ",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Row(
                      children: homeController.otp
                          .toString()
                          .split("")
                          .map((e) => Container(
                              margin: EdgeInsets.symmetric(horizontal: 2.sp),
                              alignment: Alignment.center,
                              width: 20.sp,
                              height: 25.sp,
                              decoration: BoxDecoration(
                                  color: AppColors.yellow230,
                                  borderRadius: BorderRadius.circular(5.sp),
                                  border: Border.all(
                                      color: Get.theme.indicatorColor
                                          .withOpacity(.5))),
                              child: Text(e)))
                          .toList())
                ],
              ),
              SizedBox(
                height: 15.sp,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "${homeController.driverName ?? " "}  ",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                    WidgetSpan(
                        child: Icon(
                      Icons.star,
                      color: AppColors.yellow230,
                    )),
                    TextSpan(
                        text: "  ${homeController.rating ?? 0} ",
                        style: TextStyle(
                            fontSize: 20.sp, color: Get.theme.indicatorColor)),
                  ])),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeController.makePhoneCall();
                        },
                        child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone)),
                      ),
                      // SizedBox(
                      //   width: 15.sp,
                      // ),
                      // CircleWithIcon(
                      //     height: 40.sp,
                      //     padding: EdgeInsets.all(5.sp),
                      //     child: Icon(Icons.message),
                      //     color: AppColors.yellow230),
                    ],
                  ),
                ],
              ),
              Text("(${homeController.tripType})"),
              SizedBox(
                height: 20.sp,
              ),
              Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color: Get.theme.indicatorColor.withOpacity(.5))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SvgPicture.asset(
                          AppIcons.pinLocationIcon,
                          height: 30.sp,
                        ),
                        SvgPicture.asset(AppIcons.mapLine),
                        SvgPicture.asset(
                          AppIcons.currentLocationIcon,
                          height: 30.sp,
                        )
                      ],
                    ),
                    SizedBox(
                      width: 270.sp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            homeController.startLocation ?? "",
                            maxLines: 1,
                          ),
                          Container(
                              width: 250.sp,
                              margin: EdgeInsets.symmetric(vertical: 10.sp),
                              height: 1.sp,
                              color: Get.theme.indicatorColor.withOpacity(.5)),
                          Text(homeController.endLocation ?? "", maxLines: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  YellowButton(
                    onTap: () {
                      Get.toNamed(AppRoutes.tripHelp);
                    },
                    text: "Help",
                    width: 220.sp,
                  ),
                  SizedBox(
                    width: 20.sp,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "Estimated price\n",
                        style: TextStyle(
                            fontSize: 12.sp,
                            color: Get.theme.indicatorColor.withOpacity(.5))),
                    TextSpan(
                        text: "₹ ${homeController.amount ?? ""} ",
                        style:
                            TextStyle(fontSize: 18.sp, color: AppColors.black))
                  ])),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}

class ReachedDestinationBottomSheet extends StatelessWidget {
  const ReachedDestinationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 190.sp,
                    child: Text(
                      "Your ride otp is ",
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Row(
                      children: homeController.otp
                          .toString()
                          .split("")
                          .map((e) => Container(
                              margin: EdgeInsets.symmetric(horizontal: 2.sp),
                              alignment: Alignment.center,
                              width: 20.sp,
                              height: 25.sp,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5.sp),
                                  border: Border.all(
                                      color: Get.theme.indicatorColor
                                          .withOpacity(.5))),
                              child: Text(e)))
                          .toList())
                ],
              ),
              SizedBox(
                height: 15.sp,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "${homeController.driverName ?? " "}  ",
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 20.sp,
                        )),
                    WidgetSpan(
                        child: Icon(
                      Icons.star,
                      color: AppColors.yellow230,
                    )),
                    TextSpan(
                        text: "  ${homeController.rating ?? 0} ",
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 20.sp,
                        )),
                  ])),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeController.makePhoneCall();
                        },
                        child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone)),
                      ),
                      // SizedBox(
                      //   width: 15.sp,
                      // ),
                      // CircleWithIcon(
                      //     height: 40.sp,
                      //     padding: EdgeInsets.all(5.sp),
                      //     child: Icon(Icons.message),
                      //     color: AppColors.yellow230),
                    ],
                  ),
                ],
              ),
              Text("(${homeController.tripType})"),
              SizedBox(
                height: 20.sp,
              ),
              Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color: Get.theme.indicatorColor.withOpacity(.5))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SvgPicture.asset(
                          AppIcons.pinLocationIcon,
                          height: 30.sp,
                        ),
                        SvgPicture.asset(AppIcons.mapLine),
                        SvgPicture.asset(
                          AppIcons.currentLocationIcon,
                          height: 30.sp,
                        )
                      ],
                    ),
                    SizedBox(
                      width: 270.sp,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            homeController.startLocation ?? "",
                            maxLines: 1,
                          ),
                          Container(
                              width: 250.sp,
                              margin: EdgeInsets.symmetric(vertical: 10.sp),
                              height: 1.sp,
                              color: Get.theme.indicatorColor.withOpacity(.5)),
                          Text(homeController.endLocation ?? "", maxLines: 1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  YellowButton(
                    onTap: () {
                      Get.toNamed(AppRoutes.tripHelp);
                    },
                    text: "Help",
                    width: 220.sp,
                  ),
                  SizedBox(
                    width: 20.sp,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "Estimated price\n",
                        style: TextStyle(
                            fontSize: 12.sp,
                            color: Get.theme.indicatorColor.withOpacity(.5))),
                    TextSpan(
                        text: "₹ ${homeController.amount ?? ""} ",
                        style:
                            TextStyle(fontSize: 18.sp, color: AppColors.black))
                  ])),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }
}

class GoingToDestinationBottomSheet extends StatelessWidget {
  const GoingToDestinationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10.sp),
                topRight: Radius.circular(10.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                " ${homeController.driverName} is taking you to your destination",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(
                height: 15.sp,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "${homeController.driverName ?? " "}  ",
                        style:
                            TextStyle(fontSize: 20.sp, color: AppColors.black)),
                    WidgetSpan(
                        child: Icon(
                      Icons.star,
                      color: AppColors.yellow230,
                    )),
                    TextSpan(
                        text: "  ${homeController.rating ?? 0} ",
                        style: TextStyle(
                          fontSize: 20.sp,
                        )),
                  ])),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          homeController.makePhoneCall();
                        },
                        child: CircleWithIcon(
                            height: 40.sp,
                            padding: EdgeInsets.all(5.sp),
                            color: AppColors.yellow230,
                            child: Icon(Icons.phone)),
                      ),
                      // SizedBox(
                      //   width: 15.sp,
                      // ),
                      // CircleWithIcon(
                      //     height: 40.sp,
                      //     padding: EdgeInsets.all(5.sp),
                      //     child: Icon(Icons.message),
                      //     color: AppColors.yellow230),
                    ],
                  ),
                ],
              ),
              Text("(${homeController.tripType})"),
              SizedBox(
                height: 20.sp,
              ),
              Container(
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.sp),
                    border: Border.all(
                        color: Get.theme.indicatorColor.withOpacity(.5))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        SvgPicture.asset(
                          AppIcons.pinLocationIcon,
                          height: 30.sp,
                        ),
                        SvgPicture.asset(AppIcons.mapLine),
                        SvgPicture.asset(
                          AppIcons.currentLocationIcon,
                          height: 30.sp,
                        )
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          homeController.startLocation ?? " ",
                          maxLines: 1,
                        ),
                        Container(
                            width: 250.sp,
                            margin: EdgeInsets.symmetric(vertical: 10.sp),
                            height: 1.sp,
                            color: Get.theme.indicatorColor.withOpacity(.5)),
                        Text(homeController.endLocation ?? "", maxLines: 1),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  YellowButton(
                    onTap: () {
                      Get.toNamed(AppRoutes.tripHelp);
                    },
                    text: "Help",
                    width: 220.sp,
                  ),
                  SizedBox(
                    width: 20.sp,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: "Estimated price\n",
                        style: TextStyle(
                            fontSize: 12.sp,
                            color: Get.theme.indicatorColor.withOpacity(.5))),
                    TextSpan(
                        text: "₹ ${homeController.amount ?? ""} ",
                        style:
                            TextStyle(fontSize: 18.sp, color: AppColors.black))
                  ])),
                ],
              )
            ],
          ),
        ),
      ],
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
          color: Get.theme.primaryColor,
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

class MakingPaymentBottomSheet extends StatelessWidget {
  const MakingPaymentBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(top: 60.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                  topRight: Radius.circular(10.sp),
                  topLeft: Radius.circular(10.sp))),
          width: Get.width,
          child: ListView(
            padding: EdgeInsets.all(20.sp),
            shrinkWrap: true,
            children: [
              SizedBox(
                height: 10.sp,
              ),

              SizedBox(
                height: 12.sp,
              ),
              Text(
                homeController.driverName ?? "",
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w500),
              ),
              SizedBox(
                height: 5.sp,
              ),
              Text(
                homeController.vehicle ?? "",
                style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: Get.theme.indicatorColor.withOpacity(.5)),
              ),

              Container(
                margin: EdgeInsets.symmetric(vertical: 16.sp),
                color: AppColors.grey229,
                height: 1.sp,
              ),

              Container(
                width: Get.width,
                color: AppColors.grey249,
                padding: EdgeInsets.symmetric(vertical: 15.sp),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Invoice",
                      style: TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 16.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 16.sp,
              ),

              InvoiceListingItem(
                text: "Trip Fare",
                amount: homeController.fare,
              ),
              SizedBox(
                height: 15.sp,
              ),
              InvoiceListingItem(
                text: "Promo",
                amount: homeController.promo,
              ),
              SizedBox(
                height: 15.sp,
              ),
              InvoiceListingItem(
                text: "Tax",
                amount: homeController.tax,
              ),

              Container(
                margin: EdgeInsets.symmetric(vertical: 10.sp),
                color: AppColors.grey229,
                height: 1.sp,
              ),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(
                  "Grand total",
                  style: TextStyle(
                      color: Get.theme.indicatorColor.withOpacity(.5),
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  "₹ ${homeController.total}",
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
                )
              ]),
              SizedBox(
                height: 15.sp,
              ),
              GestureDetector(
                  onTap: () {
                    Get.bottomSheet(
                      PaymentMethodBottomSheet(),
                    );
                  },
                  child: CashWidget()),
              SizedBox(
                height: 15.sp,
              ),
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 24.sp),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       Text(
              //         "Your Payment",
              //         style: TextStyle(fontSize: 14.sp),
              //       ),
              //       Text(
              //         "₹" +
              //             RideStartController.to.paymentData.value.total.toString(),
              //         style: TextStyle(fontSize: 14.sp),
              //       ),
              //     ],
              //   ),
              // ),

              GreenButton(
                text: "Pay Now",
                onTap: () => {
                  if (homeController.paymentType.value == "CSH")
                    {homeController.checkoutCashPayment()}
                  else
                    {
                      homeController.checkOut(200),
                    }

                  // homeController.passengerState.value = PassengerState.idle
                },
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          child: SizedBox(
            width: Get.width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppNetworkImage(
                  height: 100.sp,
                  width: 100.sp,
                  radius: 100.sp,
                  imageUrl: homeController.profileImage ?? "",
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class InvoiceListingItem extends StatelessWidget {
  String text;
  String? amount;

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
  String amount;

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

class SearchDestination extends StatelessWidget {
  const SearchDestination({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: Get.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.sp),
                topRight: Radius.circular(20.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              AppTextFormField(
                  readOnly: true,
                  onTap: () => Get.toNamed(AppRoutes.selectLocations),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.sp),
                      borderSide: BorderSide(color: AppColors.grey93)),
                  placeHolder: "Search Destination",
                  prefixIcon: Container(
                      padding: EdgeInsets.symmetric(horizontal: 15.sp),
                      child: SvgPicture.asset(AppIcons.searchIcon)),
                  controller: TextEditingController(),
                  header: ""),
              SizedBox(
                height: 10.sp,
              ),
              // Text(
              //   "Explore",
              //   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp),
              // ),
              // SizedBox(
              //   height: 10.sp,
              // ),
              // Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: homeController.tripTypes
              //         .map((trip) =>
              //         SolidButton(
              //           height: 50.sp,
              //           width: 155.sp,
              //           prefixIcon: Image.asset(
              //             trip.image,
              //             width: 50.sp,
              //           ),
              //           text: trip.text,
              //           onTap: () {
              //             homeController.selectedTripTypes.value = trip;
              //             Get.toNamed(AppRoutes.selectLocations);
              //           },
              //         ))
              //         .toList())
            ],
          ),
        ),
      ],
    );
  }
}

class DropSuggestionWidget extends StatelessWidget {
  DropSuggestionModel item;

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
  const OrderConfirmPopUp({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        width: Get.width,
        padding: EdgeInsets.all(10.sp),
        margin: EdgeInsets.all(10.sp),
        decoration: BoxDecoration(
          color: Get.theme.primaryColor,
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
              "Please hold! we are searching for nearby driver for you",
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: () => homeController.googleMapController?.animateCamera(
            CameraUpdate.newLatLng(LatLng(
                homeController.currentLocation?.latitude ?? 0.0,
                homeController.currentLocation?.longitude ?? 0.0)),
          ),
          child: Container(
              padding: EdgeInsets.all(5.sp),
              margin: EdgeInsets.all(10.sp),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Get.theme.primaryColor,
                boxShadow: [
                  BoxShadow(
                      color: AppColors.black.withOpacity(.1),
                      offset: Offset(3, 3),
                      blurRadius: 5,
                      spreadRadius: 5)
                ],
              ),
              child: Icon(Icons.location_searching)),
        ),
      ],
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
          color: Get.theme.primaryColor,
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
              : Get.theme.primaryColor,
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
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  paymentOption.subtext ?? "",
                  style: const TextStyle(fontSize: 12),
                )
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [],
            )
          ],
        ),
      );
    }));
  }
}
