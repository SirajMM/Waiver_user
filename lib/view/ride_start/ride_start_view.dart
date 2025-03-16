import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/backend/model/ride_start/ride_start_model.dart';
import 'package:waiver_user/controller/ride_start/ride_start_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/error_page/error_page.dart';

class RideStartScreen extends StatelessWidget {
  const RideStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (value) => Get.toNamed(AppRoutes.getTripHelp()),
      child: Scaffold(
        bottomSheet: BottomSheetWidget(),
        body: Column(
          children: [
            // Print polyline coordinates for debugging
            GetX<RideStartController>(
              builder: (controller) {
                return controller.isLoading.value
                    ? CircularProgressIndicator()
                    : controller.isError.value
                        ? ErrorPage()
                        : Expanded(
                            child: GoogleMap(
                              mapType: MapType.terrain,
                              onMapCreated: (GoogleMapController
                                  googleMapController) async {
                                controller.googleMapController =
                                    googleMapController;
                                await controller.onMapCreate();
                              },
                              initialCameraPosition: CameraPosition(
                                zoom: 13,
                                target: LatLng(
                                    controller
                                            .currentPosition.value?.latitude ??
                                        0.0,
                                    controller
                                            .currentPosition.value?.longitude ??
                                        0.0),
                              ),
                              markers: {
                                Marker(
                                  markerId: MarkerId("new"),
                                  icon: controller.customIcon ??
                                      BitmapDescriptor.defaultMarker,
                                  position: LatLng(
                                      controller.currentPosition.value
                                              ?.latitude ??
                                          0.0,
                                      controller.currentPosition.value
                                              ?.longitude ??
                                          0.0),
                                ),
                                Marker(
                                  markerId: MarkerId("destination"),
                                  icon: controller.destinationIcon ??
                                      BitmapDescriptor.defaultMarker,
                                  position: LatLng(
                                      controller.destination.value?.latitude ??
                                          0.0,
                                      controller.destination.value?.longitude ??
                                          0.0),
                                )
                              },
                              polylines: {
                                Polyline(
                                  polylineId: PolylineId("route"),
                                  points: controller.polylineCoordinates,
                                  color: Colors
                                      .blue, // Set polyline color for debugging
                                  width: 5, // Set polyline width for debugging
                                )
                              },
                            ),
                          );
              },
            )
          ],
        ),
      ),
    );
  }
}

class BottomSheetWidget extends StatelessWidget {
  const BottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final RideStartController rideStartController = Get.find();
    return Obx(() {
      return Container(
        padding: EdgeInsets.all(24.sp),
        width: Get.width,
        height: 380.sp,
        color: AppColors.white,
        child: ListView(
          shrinkWrap: true,
          children: [
            SizedBox(
              height: 27.sp,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  "Your Ride Completion Otp",
                  style:
                      TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
                ),
                Obx(() {
                  return Text(
                    rideStartController.rideOtp.toString(),
                    style:
                        TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
                  );
                }),
              ],
            ),
            SizedBox(
              height: 19.sp,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                AppNetworkImage(
                  imageUrl:
                      rideStartController.rideData.value.profileImage ?? "",
                  height: 50.sp,
                  width: 50.sp,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          rideStartController.rideData.value.driverName ??
                              "David William ",
                          style: TextStyle(
                              fontSize: 16.sp, fontWeight: FontWeight.w500),
                        ),
                        Icon(
                          Icons.star_rate_rounded,
                          color: AppColors.yellow,
                        ),
                        Text(
                          rideStartController.rideData.value.rating.toString(),
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    Text(
                      rideStartController.rideData.value.vehicle ??
                          "Lamborghini Urus",
                      style:
                          TextStyle(fontSize: 12.sp, color: AppColors.grey93),
                    ),
                  ],
                ),
                Container(
                  height: 30.sp,
                  width: 30.sp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellow230,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.call_rounded,
                    ),
                  ),
                ),
                Container(
                  height: 30.sp,
                  width: 30.sp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellow230,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.message,
                      size: 21,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 16.sp,
            ),
            Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.sp),
                  border: Border.all(color: AppColors.grey155, width: 1.5.sp)),
              padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 15.sp),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    AppIcons.startAndStop,
                    height: 100.sp,
                  ),
                  Container(
                    height: 80.sp,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(() {
                          return Container(
                            child: Text(
                              rideStartController
                                      .rideData.value.startLocation ??
                                  "Kallai",
                              maxLines: 2,
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                        SizedBox(
                          height: 14.sp,
                        ),
                        Container(
                          height: 1.5.sp,
                          width: 200.sp,
                          color: AppColors.grey155.withOpacity(0.5),
                        ),
                        SizedBox(
                          height: 14.sp,
                        ),
                        Container(
                          width: 230.sp,
                          child: Text(
                            rideStartController.rideData.value.endLocation ??
                                "Panniyankara",
                            maxLines: 2,
                            style: TextStyle(fontSize: 14.sp),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 16.sp,
            ),
            SizedBox(
              height: 24.sp,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.toNamed(AppRoutes.tripHelp);
                  },
                  child: GreenButton(
                    text: "Help",
                    width: 200.sp,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Estimated price"),
                    Text(
                      rideStartController.rideData.value.amount ?? "₹ 500",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    )
                  ],
                )
              ],
            )
          ],
        ),
      );
    });
  }
}

// class InvoiceBottomSheet extends StatelessWidget {
//   const InvoiceBottomSheet({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final RideStartController rideStartController = Get.find();
//     return Obx(() {
//       return Container(
//         color: AppColors.white,
//         width: Get.width,
//         child: ListView(
//           // crossAxisAlignment: CrossAxisAlignment.center,
//           shrinkWrap: true,
//           children: [
//             SizedBox(
//               height: 10.sp,
//             ),
//             SizedBox(height: 50.sp, child: Image.asset(AppImages.driver)),
//             SizedBox(
//               height: 12.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Text(
//                 rideStartController.rideData.value.driverName ??
//                     "David William",
//                 style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w500),
//               ),
//             ),
//             SizedBox(
//               height: 5.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Text(
//                 rideStartController.rideData.value.vehicle ??
//                     "Lamborghini Urus- KL 65 M50",
//                 style: TextStyle(
//                     fontSize: 16.sp,
//                     fontWeight: FontWeight.w400,
//                     color: AppColors.grey93),
//               ),
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 24.sp),
//               color: AppColors.grey229,
//               height: 1.sp,
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Text(
//                 "Add a tip to David William",
//                 style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
//               ),
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: rideStartController.tipMoney
//                   .map((element) => GestureDetector(
//                         onTap: () {
//                           rideStartController.selected.value = element.amount;
//                         },
//                         child: TipWidget(
//                           item: element,
//                         ),
//                       ))
//                   .toList(),
//             ),
//             SizedBox(
//               height: 50.sp,
//             ),
//             Container(
//               height: 52.sp,
//               width: Get.width,
//               color: AppColors.grey249,
//               padding: EdgeInsets.only(left: 24.sp),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Text(
//                     "Invoice",
//                     style:
//                         TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Trip Fare",
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                   Text(
//                     "₹" +
//                         ((rideStartController.paymentData.value.fare ?? 0)
//                             .toString()),
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 14.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Promo",
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                   Text(
//                     "₹" +
//                         (rideStartController.paymentData.value.promo ?? 0)
//                             .toString(),
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 14.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Tax",
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                   Text(
//                     "₹" + rideStartController.paymentData.value.tax.toString(),
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 14.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Tip",
//                     style: TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                   ),
//                   Obx(() {
//                     return Text(
//                       "₹" + rideStartController.selected.value,
//                       style:
//                           TextStyle(color: AppColors.grey93, fontSize: 14.sp),
//                     );
//                   }),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 24.sp),
//               color: AppColors.grey229,
//               height: 1.sp,
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Your Payment",
//                     style: TextStyle(fontSize: 14.sp),
//                   ),
//                   Text(
//                     "₹" +
//                         rideStartController.paymentData.value.total.toString(),
//                     style: TextStyle(fontSize: 14.sp),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(
//               height: 24.sp,
//             ),
//             CouponWidget(),
//             SizedBox(
//               height: 12.sp,
//             ),
//             CashWidget(),
//             SizedBox(
//               height: 24.sp,
//             ),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 24.sp),
//               child: GreenButton(text: "Pay Now"),
//             ),
//             SizedBox(
//               height: 30.sp,
//             ),
//           ],
//         ),
//       );
//     });
//   }
// }

class TipWidget extends StatelessWidget {
  final Tip item;

  TipWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final RideStartController rideStartController = Get.find();
    return Obx(() {
      return Container(
        width: 76.sp,
        height: 52.sp,
        margin: EdgeInsets.only(right: 24.sp),
        decoration: BoxDecoration(
            color: rideStartController.selected.value == item.amount
                ? AppColors.yellow230
                : AppColors.grey249,
            borderRadius: BorderRadius.circular(10)),
        child: Center(
          child: Text("₹" + item.amount.toString()),
        ),
      );
    });
  }
}

class CashWidget extends StatelessWidget {
  const CashWidget({Key? key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 24.sp, right: 24.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            AppIcons.cashYellowIcon,
            height: 30.sp,
          ),
          SizedBox(
            width: 12.sp,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Cash",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
              Text(
                "You can pay via cash or UPI for your ride",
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

class CouponWidget extends StatelessWidget {
  const CouponWidget({Key? key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 24.sp, right: 24.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            AppIcons.couponIcon,
            color: AppColors.violet,
            height: 30.sp,
          ),
          SizedBox(
            width: 12.sp,
          ),
          Text(
            "You Saved ₹80 with this Coupon ",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
          const Spacer(),
          SvgPicture.asset(AppIcons.arrowRight),
        ],
      ),
    );
  }
}
