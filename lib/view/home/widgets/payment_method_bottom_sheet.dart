import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../backend/model/ride_option/ride_options_model.dart';
import '../../../controller/home/home_controller.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import 'initial_loading_bottomsheet.dart';

class PaymentMethodBottomSheet extends StatelessWidget {
  const PaymentMethodBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    // Same route-trace loader as the home sheet, instead of the old bars.
    return Obx(() => home.isRideOptionsLoading.value
        ? const LoadingBottomSheet(message: 'Loading payment methods')
        : _content(context));
  }

  Widget _content(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      // Plain Builder: the loading flag (this sheet's only observable) is now
      // read by the Obx in build(); each row has its own GetX for selection.
      child: Builder(builder: (context) {
        final controller = Get.find<HomeController>();
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
          shrinkWrap: true,
          children: [
            Row(
              children: [
                BackArrow(onTap: Get.back),
              ],
            ),
            SizedBox(height: 20.sp),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: controller.paymentOption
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
    HomeController homeController = Get.find<HomeController>();
    return GestureDetector(onTap: () {
      if (paymentOption.name == "Pay Driver") {
        homeController.paymentType.value = "CSH";
        // box.write(BoxKeys.paymentMethod, "CSH");
      } else {
        homeController.paymentType.value = "ONL";
        // box.write(BoxKeys.paymentMethod, "ONL");
      }
      homeController.selectedPaymentMethod.value = paymentOption;
      homeController.changePaymentMethod();
    }, child: GetX<HomeController>(builder: (controller) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.sp),
        padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
        decoration: BoxDecoration(
          color: controller.selectedPaymentMethod.value == paymentOption
              ? AppColors.yellow230
              : context.theme.primaryColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.theme.dividerColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 43.sp,
              child: paymentOption.name == "Pay Driver"
                  ? Icon(
                      Icons.currency_rupee,
                      color:
                          controller.selectedPaymentMethod.value == paymentOption ? Colors.black : null,
                    )
                  : Icon(
                      Icons.credit_card,
                      color:
                          controller.selectedPaymentMethod.value == paymentOption ? Colors.black : null,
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
                    color: controller.selectedPaymentMethod.value == paymentOption ? Colors.black : null,
                  ),
                ),
                Text(
                  paymentOption.subtext ?? "",
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.selectedPaymentMethod.value == paymentOption ? Colors.black : null,
                  ),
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
