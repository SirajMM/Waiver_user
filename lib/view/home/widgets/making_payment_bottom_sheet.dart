import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/view/home/home_view.dart';

import '../../../core/widgets/app_network_image.dart';

class MakingPaymentBottomSheet extends StatelessWidget {
  const MakingPaymentBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(top: 60.sp),
          decoration: BoxDecoration(
              color: context.theme.primaryColor,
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
                    color: context.theme.indicatorColor.withOpacity(.5)),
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
                      color: context.theme.indicatorColor.withOpacity(.5),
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
                      homeController.checkOut(homeController.total),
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
