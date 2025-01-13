// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:waiver_client/app_network_image/app_network_image.dart';
// import 'package:waiver_client/app_routes/app_routes.dart';
// import 'package:waiver_client/trip_start/trip_start_controller.dart';
//
// import '../app_buttons/app_buttons.dart';
// import '../app_colors/app_colors.dart';
// import '../assets/icons.dart';
//
// class TripStartScreen extends StatelessWidget {
//   const TripStartScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     Get.put(TripStartController());
//     return PopScope(
//       canPop: true,
//       onPopInvoked: (value) => Get.toNamed(AppRoutes.tripHelp),
//       child: Scaffold(
//         bottomSheet: BottomSheetWidget(),
//         body: Column(
//           children: [
//             Expanded(
//               child: GetX<TripStartController>(
//                 builder: (controller) {
//                   return controller.isLoading.value
//                       ? Center(child: CircularProgressIndicator())
//                       : GetX<TripStartController>(
//                           builder: (logic) {
//                             return GoogleMap(
//                               onMapCreated: (googleMapController) async {
//                                 controller.googleMapController =
//                                     googleMapController;
//                                 controller.googleMapController?.animateCamera(
//                                   CameraUpdate.newLatLng(LatLng(
//                                     TripStartController
//                                             .to.destination?.latitude ??
//                                         0,
//                                     TripStartController
//                                             .to.destination?.longitude ??
//                                         0,
//                                   )),
//                                 );
//                                 print(
//                                     "TripStartController.to.sourceLocation.value");
//                                 print(TripStartController
//                                     .to.driverLocation.value);
//                               },
//                               onCameraMove: (value) {
//                                 print(value.target.latitude);
//                                 print(value.target.latitude);
//                               },
//                               mapType: MapType.terrain,
//                               initialCameraPosition: CameraPosition(
//                                 target: LatLng(
//                                     TripStartController.to.driverLocation.value
//                                             ?.latitude ??
//                                         0,
//                                     TripStartController.to.driverLocation.value
//                                             ?.longitude ??
//                                         0),
//                                 zoom: 14.4746,
//                               ),
//                               polylines: {
//                                 Polyline(
//                                   polylineId: PolylineId("route"),
//                                   points: controller.polylineCoordinates.value,
//                                   color: Colors
//                                       .blue, // Set polyline color for debugging
//                                   width: 5, // Set polyline width for debugging
//                                 )
//                               },
//                               markers: {
//                                 Marker(
//                                   icon: TripStartController.to.driverIcon ??
//                                       BitmapDescriptor.defaultMarker,
//                                   markerId: MarkerId("driver"),
//                                   position: TripStartController
//                                           .to.driverLocation.value ??
//                                       LatLng(0, 0),
//                                 ),
//                                 Marker(
//                                     markerId: MarkerId("pickup"),
//                                     icon: TripStartController.to.customIcon ??
//                                         BitmapDescriptor.defaultMarker,
//                                     position:
//                                         TripStartController.to.destination ??
//                                             LatLng(0, 0)),
//                               },
//                             );
//                           },
//                         );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class BackArrow extends StatelessWidget {
//   final void Function()? onTap;
//
//   const BackArrow({super.key, this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//         onTap: onTap,
//         child: Container(
//             decoration: BoxDecoration(
//                 color: AppColors.white,
//                 border: Border.all(color: AppColors.grey155, width: 1.5.sp),
//                 shape: BoxShape.circle),
//             padding: EdgeInsets.all(5.sp),
//             child: SvgPicture.asset(
//               AppIcons.arrowLeft,
//             )));
//   }
// }
//
// class BottomSheetWidget extends StatelessWidget {
//   const BottomSheetWidget({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(24.sp),
//       width: Get.width,
//       height: 510.sp,
//       color: AppColors.white,
//       child: Column(
//         children: [
//           // Text(
//           //   "Your Ride is arriving in 3 mins",
//           //   style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20.sp),
//           // ),
//           SizedBox(
//             height: 27.sp,
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               Text(
//                 "Your ride OTP",
//                 style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
//               ),
//               Obx(() {
//                 return Text(
//                   TripStartController.to.rideOtp.toString(),
//                   style:
//                       TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
//                 );
//               }),
//             ],
//           ),
//           SizedBox(
//             height: 19.sp,
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               AppNetworkImage(
//                 imageUrl:
//                     TripStartController.to.rideData.value.profileImage ?? "",
//                 height: 50.sp,
//                 width: 50.sp,
//               ),
//               Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Obx(() {
//                         return Text(
//                           TripStartController.to.rideData.value.driverName ??
//                               "David William ",
//                           style: TextStyle(
//                               fontSize: 16.sp, fontWeight: FontWeight.w500),
//                         );
//                       }),
//                       Icon(
//                         Icons.star_rate_rounded,
//                         color: AppColors.yellow,
//                       ),
//                       Obx(() {
//                         return Text(
//                           TripStartController.to.rideData.value.rating
//                                   .toString() ??
//                               "4.9",
//                           style: TextStyle(
//                               fontSize: 14.sp, fontWeight: FontWeight.w500),
//                         );
//                       }),
//                     ],
//                   ),
//                   Obx(() {
//                     return Text(
//                       TripStartController.to.rideData.value.vehicle ??
//                           "Lamborghini Urus",
//                       style:
//                           TextStyle(fontSize: 12.sp, color: AppColors.grey93),
//                     );
//                   }),
//                 ],
//               ),
//               SizedBox(),
//               SizedBox(),
//               Container(
//                 height: 30.sp,
//                 width: 30.sp,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: AppColors.yellow230,
//                 ),
//                 child: const Center(
//                   child: Icon(
//                     Icons.call_rounded,
//                   ),
//                 ),
//               ),
//               Container(
//                 height: 30.sp,
//                 width: 30.sp,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: AppColors.yellow230,
//                 ),
//                 child: const Center(
//                   child: Icon(
//                     Icons.message,
//                     size: 21,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(
//             height: 16.sp,
//           ),
//           Container(
//             decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8.sp),
//                 border: Border.all(color: AppColors.grey155, width: 1.5.sp)),
//             padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 15.sp),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Image.asset(
//                   AppIcons.startAndStop,
//                   height: 100.sp,
//                 ),
//                 Container(
//                   height: 80.sp,
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Obx(() {
//                         return Container(
//                           child: Text(
//                             TripStartController
//                                     .to.rideData.value.startLocation ??
//                                 "Kallai",
//                             maxLines: 2,
//                             style: TextStyle(fontSize: 14.sp),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         );
//                       }),
//                       SizedBox(
//                         height: 14.sp,
//                       ),
//                       Container(
//                         height: 1.5.sp,
//                         width: 200.sp,
//                         color: AppColors.grey155.withOpacity(0.5),
//                       ),
//                       SizedBox(
//                         height: 14.sp,
//                       ),
//                       Obx(() {
//                         return Container(
//                           width: 230.sp,
//                           child: Text(
//                             TripStartController.to.rideData.value.endLocation ??
//                                 "Panniyankara",
//                             maxLines: 2,
//                             style: TextStyle(fontSize: 14.sp),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         );
//                       }),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(
//             height: 16.sp,
//           ),
//           CouponWidget(),
//           SizedBox(
//             height: 12.sp,
//           ),
//           Center(
//             child: Container(
//               height: 1.sp,
//               margin: EdgeInsets.only(left: 24.sp, right: 24.sp),
//               color: AppColors.grey155,
//             ),
//           ),
//           SizedBox(
//             height: 20.sp,
//           ),
//           CashWidget(),
//           SizedBox(
//             height: 24.sp,
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   Get.toNamed(AppRoutes.tripHelp);
//                 },
//                 child: GreenButton(
//                   text: "Help",
//                   width: 200.sp,
//                 ),
//               ),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("Estimated price"),
//                   Text(
//                     TripStartController.to.rideData.value.amount ?? "₹ 500",
//                     style: TextStyle(fontWeight: FontWeight.w600),
//                   )
//                 ],
//               )
//             ],
//           )
//         ],
//       ),
//     );
//   }
// }
//
// class CouponWidget extends StatelessWidget {
//   const CouponWidget({Key? key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Image.asset(
//           AppIcons.couponIcon,
//           color: AppColors.violet,
//           height: 30.sp,
//         ),
//         SizedBox(
//           width: 12.sp,
//         ),
//         Text(
//           "You Saved ₹80 with this Coupon ",
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             fontSize: 14.sp,
//           ),
//         ),
//         const Spacer(),
//         SvgPicture.asset(AppIcons.arrowRight),
//       ],
//     );
//   }
// }
//
// class CashWidget extends StatelessWidget {
//   const CashWidget({Key? key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Image.asset(
//           AppIcons.cashYellowIcon,
//           height: 30.sp,
//         ),
//         SizedBox(
//           width: 12.sp,
//         ),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Cash",
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 14.sp,
//               ),
//             ),
//             Text(
//               "You can pay via cash or UPI for your ride",
//               style: TextStyle(fontSize: 12.sp),
//             ),
//           ],
//         ),
//         const Spacer(),
//         SvgPicture.asset(AppIcons.arrowRight),
//       ],
//     );
//   }
// }
