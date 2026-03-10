import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/view/home/widgets/payment_method_bottom_sheet.dart';

import '../../../assets/icons.dart';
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
                    color: AppColors.black.withValues(alpha: .1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius:
                  BorderRadius.only(topRight: Radius.circular(10.sp), topLeft: Radius.circular(10.sp))),
          width: Get.width,
          child: GetX<HomeController>(
            builder: (controller) {
              return ListView(
                padding: EdgeInsets.only(
                  left: 20.sp,
                  right: 20.sp,
                  top: 20.sp,
                  bottom: 20.sp,
                ),
                shrinkWrap: true,
                children: [
                  SizedBox(
                    height: 10.sp,
                  ),
                  SizedBox(
                    height: 12.sp,
                  ),
                  Text(
                    controller.driverName.value,
                    style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(
                    height: 5.sp,
                  ),
                  Text(
                    controller.vehicle.value,
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: context.theme.tabBarTheme.indicatorColor?.withValues(alpha: .5)),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 16.sp),
                    color: AppColors.grey229,
                    height: 1.sp,
                  ),
                  Container(
                    width: Get.width,
                    color: context.theme.cardColor,
                    padding: EdgeInsets.symmetric(vertical: 15.sp, horizontal: 10),
                    child: Text(
                      "Invoice",
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
                    ),
                  ),
                  SizedBox(
                    height: 16.sp,
                  ),
                  InvoiceListingItem(
                    text: "Trip Fare",
                    amount: controller.fare,
                  ),
                  SizedBox(
                    height: 15.sp,
                  ),
                  InvoiceListingItem(
                    text: "Promo",
                    amount: controller.promo,
                  ),
                  SizedBox(
                    height: 15.sp,
                  ),
                  InvoiceListingItem(
                    text: "Tax",
                    amount: controller.tax,
                  ),
                  SizedBox(
                    height: 15.sp,
                  ),
                  InvoiceListingItem(
                    text: "Discount",
                    amount: controller.discountAmount.value,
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
                          color: context.theme.tabBarTheme.indicatorColor?.withValues(alpha: .5),
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700),
                    ),
                    Text(
                      "₹ ${controller.total}",
                      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
                    )
                  ]),
                  SizedBox(
                    height: 15.sp,
                  ),
                  GestureDetector(
                      onTap: () {
                        Get.bottomSheet(PaymentMethodBottomSheet());
                      },
                      child: CashWidget()),
                  SizedBox(
                    height: 15.sp,
                  ),
                  GreenButton(
                    text: "Pay Now",
                    onTap: () {
                      if (controller.paymentType.value == "CSH") {
                        controller.checkoutCashPayment();
                      } else {
                        controller.checkOut();
                      }

                      // homeController.passengerState.value = PassengerState.idle
                    },
                  ),
                ],
              );
            },
          ),
        ),
        Positioned(
          top: 0,
          child: SizedBox(
            width: Get.width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(() => AppNetworkImage(
                      height: 100.sp,
                      width: 100.sp,
                      radius: 100.sp,
                      imageUrl: Get.find<HomeController>().profileImage.value,
                    )),
              ],
            ),
          ),
        ),
      ],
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

class CashWidget extends StatelessWidget {
  const CashWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 24.sp, right: 24.sp),
      child: GetX<HomeController>(
        builder: (controller) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              controller.paymentType.value == "CSH"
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
                      controller.paymentType.value == "CSH" ? "Cash" : "Online Payment",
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
              SvgPicture.asset(
                AppIcons.arrowRight,
                color: context.theme.textTheme.bodyMedium!.color,
              ),
            ],
          );
        },
      ),
    );
  }
}
