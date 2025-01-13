import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/ride_option/ride_options_model.dart';
import 'package:waiver_user/controller/booking/booking_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/snackbar.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomSheet: const BottomSheetWidget(),
      // body: GetX<BookingController>(
      //   builder: (controller) {
      //     return controller.isLoading.value
      //         ? const LoadingBarsAnimation()
      //         : controller.isError.value
      //             ? ErrorPage()
      //             : controller.rideOptionData.isEmpty
      //                 ? EmptyPage(
      //                     text: "Location Not Serviceable",
      //                   )
      //                 : Stack(
      //                     children: [
      //                       GetX<HomeController>(builder: (controller) {
      //                         return GoogleMap(
      //                           mapType: MapType.terrain,
      //                           initialCameraPosition: CameraPosition(
      //                             target: LatLng(
      //                               controller.startLocation?.latitude.value ??
      //                                   0,
      //                               controller.startLocation?.longitude.value ??
      //                                   0,
      //                             ),
      //                             zoom: 15,
      //                           ),
      //                         );
      //                       }),
      //                       Column(
      //                         crossAxisAlignment: CrossAxisAlignment.start,
      //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                         children: [
      //                           Padding(
      //                             padding:
      //                                 EdgeInsets.only(left: 24.sp, top: 40.sp),
      //                             child: BackArrow(
      //                               onTap: () => Get.back(),
      //                             ),
      //                           ),
      //                           Container(
      //                             padding: EdgeInsets.only(
      //                                 top: 40.sp, bottom: 10.sp),
      //                             decoration: BoxDecoration(
      //                               color: AppColors.white,
      //                               borderRadius: const BorderRadius.only(
      //                                 topRight: Radius.circular(10),
      //                                 topLeft: Radius.circular(10),
      //                               ),
      //                             ),
      //                             child: Column(
      //                               mainAxisAlignment: MainAxisAlignment.start,
      //                               children: [
      //                                 Column(
      //                                   mainAxisAlignment:
      //                                       MainAxisAlignment.start,
      //                                   children: BookingController
      //                                       .to.rideOptionData
      //                                       .asMap()
      //                                       .entries
      //                                       .map(
      //                                         (entry) => BookingWidget(
      //                                           item: entry.value,
      //                                           index: entry.key,
      //                                           onTap: () {
      //                                             BookingController.to
      //                                                     .selectedDriverType =
      //                                                 entry.value.type ?? "";
      //                                             BookingController
      //                                                 .to
      //                                                 .selectedIndex
      //                                                 .value = entry.key;
      //                                             BookingController
      //                                                     .to.driverType =
      //                                                 entry.value.type ?? "";
      //                                             BookingController
      //                                                     .to.rideOptionId =
      //                                                 entry.value.id ?? "";
      //                                           },
      //                                         ),
      //                                       )
      //                                       .toList(),
      //                                 ),
      //                                 SizedBox(
      //                                   height: 20.sp,
      //                                 ),
      //                                 CouponWidget(),
      //                                 SizedBox(
      //                                   height: 12.sp,
      //                                 ),
      //                                 Center(
      //                                   child: Container(
      //                                     height: 1.sp,
      //                                     margin: EdgeInsets.only(
      //                                         left: 24.sp, right: 24.sp),
      //                                     color: AppColors.grey155,
      //                                   ),
      //                                 ),
      //                                 SizedBox(
      //                                   height: 20.sp,
      //                                 ),
      //                                 CashWidget(),
      //                                 SizedBox(
      //                                   height: 100.sp,
      //                                 ),
      //                               ],
      //                             ),
      //                           ),
      //                         ],
      //                       ),
      //                     ],
      //                   );
      //   },
      // ),
    );
  }
}

// class BackArrow extends StatelessWidget {
//   final void Function()? onTap;
//
//   const BackArrow({Key? key, this.onTap}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         decoration: BoxDecoration(
//           color: AppColors.white,
//           border: Border.all(color: AppColors.grey155, width: 1.5.sp),
//           shape: BoxShape.circle,
//         ),
//         padding: EdgeInsets.all(5.sp),
//         child: SvgPicture.asset(
//           AppIcons.arrowLeft,
//         ),
//       ),
//     );
//   }
// }

class BookingWidget extends StatelessWidget {
  final RideOptionsData item;
  final int index;
  final VoidCallback onTap;

  const BookingWidget({
    super.key,
    required this.item,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    BookingController bookingController = Get.find();
    return GestureDetector(
      onTap: onTap,
      child: Obx(() {
        final isSelected = bookingController.selectedIndex.value == index;
        return Container(
          margin: EdgeInsets.only(left: 24, right: 24, bottom: 12),
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.yellow230 : AppColors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.grey155),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: 43,
                  child: AppNetworkImage(
                    imageUrl: item.image ?? "",
                  )),
              const SizedBox(width: 13),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? "",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    item.subtext ?? "",
                    style: const TextStyle(fontSize: 12),
                  )
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "₹ ${(item.cost ?? 0).toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "${((item.duration ?? 0) / 60).toStringAsFixed(0)} min",
                    style: const TextStyle(fontSize: 12),
                  )
                ],
              )
            ],
          ),
        );
      }),
    );
  }
}

class BottomSheetWidget extends StatelessWidget {
  const BottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    BookingController bookingController = Get.find();
    return Container(
      margin: EdgeInsets.fromLTRB(15.sp, 0, 15.sp, 30.sp),
      height: 52.sp,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // GestureDetector(
          //   onTap: () {
          //     if (BookingController.to.driverType == "") {
          //       Get.showSnackbar(GetSnackBar(
          //           duration: const Duration(seconds: 5),
          //           backgroundColor: Colors.transparent,
          //           padding: EdgeInsets.zero,
          //           messageText:
          //               AppSnackBar(text: "Please Select a booking option")));
          //     } else {
          //       if (BookingController.to.selectedDriverType == "CHR") {
          //         Get.bottomSheet(SelectVehicleBottomSheet());
          //       } else {
          //         BookingController.to.isScheduled = false;
          //         BookingController.to.bookingTime =
          //             BookingController.to.dateFormat.format(DateTime.now());
          //         BookingController.to.rideConfirm();
          //       }
          //     }
          //   },
          //   child: AnimatedContainer(
          //     padding: EdgeInsets.only(left: 30.sp, right: 30.sp),
          //     duration: const Duration(milliseconds: 250),
          //     decoration: BoxDecoration(
          //       color: AppColors.yellow230,
          //       borderRadius: BorderRadius.circular(10),
          //     ),
          //     child: Center(
          //       child: Text(
          //         "Book Now",
          //         style: TextStyle(
          //           fontSize: 16.sp,
          //           color: AppColors.black,
          //           fontWeight: FontWeight.w600,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          SizedBox(
            width: 23.sp,
          ),
          GestureDetector(
            onTap: () {
              if (bookingController.driverType == "") {
                Get.showSnackbar(GetSnackBar(
                    duration: const Duration(seconds: 5),
                    backgroundColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    messageText:
                        AppSnackBar(text: "Please Select a booking option")));
              } else {
                // Get.bottomSheet(SchedulePopUp());
              }
            },
            child: AnimatedContainer(
              padding: EdgeInsets.only(left: 44.sp, right: 44.sp),
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: AppColors.black,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  "Schedule",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CouponWidget extends StatelessWidget {
  const CouponWidget({super.key});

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

class CashWidget extends StatelessWidget {
  const CashWidget({super.key});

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

//
// class HelpButton extends StatelessWidget {
//   const HelpButton({Key? key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Get.toNamed(AppRoute.tripHelp);
//       },
//       child: Container(
//         height: 52.sp,
//         margin: EdgeInsets.symmetric(horizontal: 24.sp),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(10),
//           color: AppColors.yellow230,
//         ),
//         child: Center(
//           child: Text(
//             "Cancel Ride",
//             style: TextStyle(
//               fontSize: 16.sp,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class SchedulePopUp extends StatelessWidget {
//   const SchedulePopUp({Key? key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       child: BottomPicker.dateTime(
//         pickerTitle: Text('Pick a Date and Time'),
//         // Provide the required pickerTitle parameter
//         pickerTextStyle: TextStyle(
//           fontSize: 16.sp,
//           color: AppColors.black,
//         ),
//         // Optional: Style for the title
//         buttonStyle: BoxDecoration(
//           color: AppColors.yellow230,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         buttonWidth: 327.sp,
//         buttonPadding: 15.sp,
//         buttonContent: Center(
//           child: Text(
//             "Confirm",
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//               fontSize: 16.sp,
//             ),
//           ),
//         ),
//         onSubmit: (date) async {
//           print(date);
//           BookingController.to.isScheduled = true;
//           BookingController.to.bookingTime =
//               BookingController.to.dateFormat.format(date);
//           print(BookingController.to.selectedDriverType);
//           if (BookingController.to.selectedDriverType == "CHR") {
//             await Future.delayed(Duration(milliseconds: 150));
//             Get.bottomSheet(SelectVehicleBottomSheet());
//           } else {
//             BookingController.to.rideConfirm();
//           }
//
//           // BookingController.to.rideConfirm();
//         },
//         onClose: () {
//           print('Picker closed');
//         },
//         minDateTime: DateTime.now(),
//         maxDateTime: BookingController.to.twoDaysLater,
//         initialDateTime: DateTime.now(),
//       ),
//     );
//   }
// }
//
// class ScheduleConfirmPopup extends StatelessWidget {
//   const ScheduleConfirmPopup({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 400.sp,
//       child: Column(
//         children: [Image.asset(AppImages.schedulePopupImage)],
//       ),
//     );
//   }
// }
