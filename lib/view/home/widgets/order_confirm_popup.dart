import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';

import '../../../core/colors/app_colors.dart';
import '../../../core/constrains/get_storage_constants.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../helper/router.dart';

class OrderConfirmPopUp extends StatelessWidget {
  const OrderConfirmPopUp({super.key, required this.tripType});

  final String tripType;

  @override
  Widget build(BuildContext context) {
    final double paddingSize = 10.sp;
    final bool isChauffeur = tripType == DriverTypes.chauffeur;

    return PopScope(
      canPop: false,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.all(paddingSize),
        margin: EdgeInsets.all(paddingSize),
        decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.circular(paddingSize),
        ),
        child: OrderConfirmBody(isChauffeur: isChauffeur),
      ),
    );
  }
}

class OrderConfirmBody extends StatefulWidget {
  const OrderConfirmBody({super.key, required this.isChauffeur});

  final bool isChauffeur;

  @override
  _OrderConfirmBodyState createState() => _OrderConfirmBodyState();
}

class _OrderConfirmBodyState extends State<OrderConfirmBody> {
  @override
  void initState() {
    super.initState();
    Get.find<HomeController>().startTimer();
  }

  @override
  void dispose() {
    Get.find<HomeController>().cancelTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();
    return Obx(() {
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 15.sp),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Image.asset(AppImages.searchDriverBg),
          SizedBox(height: 16.sp),
          if (!controller.showRetryButton.value)
            LinearProgressIndicator(
              borderRadius: BorderRadius.circular(5.sp),
              minHeight: 10.sp,
              color: AppColors.yellow230,
              backgroundColor: AppColors.black,
            ),
          SizedBox(height: 20.sp),
          Text(
            controller.showRetryButton.value
                ? "Try again ! No ${widget.isChauffeur ? 'Chauffeur' : 'Driver'} found nearby."
                : "Please hold! We are searching for a nearby ${widget.isChauffeur ? 'Chauffeur' : 'Driver'} for you.",
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.sp),
          if (!controller.showRetryButton.value)
            GetX<HomeController>(
              builder: (controller) {
                int seconds = controller.remainingTime.value;
                String minutes = (seconds ~/ 60).toString().padLeft(2, '0');
                String sec = (seconds % 60).toString().padLeft(2, '0');
                return Text(
                  "This request will expire in : $minutes:$sec",
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppColors.red),
                  textAlign: TextAlign.center,
                );
              },
            ),
          SizedBox(height: 16.sp),
          Row(
            children: [
              Expanded(
                child: SolidButton(
                  buttonColor: controller.showRetryButton.value ? AppColors.red : null,
                  text: controller.showRetryButton.value ? "Cancel" : "Cancel Ride",
                  onTap: () {
                    controller.showRetryButton.value ? Get.back() : Get.toNamed(AppRoutes.getTripHelp());
                  },
                ),
              ),
              if (controller.showRetryButton.value) ...[
                SizedBox(width: 15.w),
                Expanded(
                  child: SolidButton(
                    text: "Retry",
                    onTap: () {
                      Get.back();
                      Get.find<RideOptionsController>().bookRide();
                    },
                  ),
                ),
              ]
            ],
          ),
        ],
      );
    });
  }
}
