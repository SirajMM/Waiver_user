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
        padding: EdgeInsets.fromLTRB(
            paddingSize, paddingSize, paddingSize, MediaQuery.paddingOf(context).bottom),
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
    HomeController controller = Get.find<HomeController>();
    RideOptionsController rideOptionsController = Get.find<RideOptionsController>();

    return Obx(() {
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 15.sp),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Image.asset(AppImages.searchDriverBg),
          SizedBox(height: 16.sp),

          /// Animate progress bar / empty state
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
            child: controller.showRetryButton.value
                ? const SizedBox.shrink(key: ValueKey("empty"))
                : LinearProgressIndicator(
                    key: const ValueKey("progress"),
                    borderRadius: BorderRadius.circular(5.sp),
                    minHeight: 10.sp,
                    color: AppColors.yellow230,
                    backgroundColor: AppColors.black,
                  ),
          ),

          SizedBox(height: 20.sp),

          /// Animate text messages
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.5),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Text(
              controller.showRetryButton.value
                  ? "Try again ! No ${widget.isChauffeur ? 'Chauffeur' : 'Driver'} found nearby."
                  : "Please hold! We are searching for a nearby ${widget.isChauffeur ? 'Chauffeur' : 'Driver'} for you.",
              key: ValueKey(controller.showRetryButton.value),
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ),

          SizedBox(height: 16.sp),

          /// Animate countdown visibility
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: controller.showRetryButton.value
                ? const SizedBox.shrink(key: ValueKey("noTimer"))
                : GetX<HomeController>(
                    key: const ValueKey("timer"),
                    builder: (controller) {
                      int seconds = controller.remainingTime.value;
                      String minutes = (seconds ~/ 60).toString().padLeft(2, '0');
                      String sec = (seconds % 60).toString().padLeft(2, '0');
                      return Text(
                        "This request will expire in : $minutes:$sec",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.red,
                        ),
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
          ),

          SizedBox(height: 16.sp),

          GetX<HomeController>(
            key: ValueKey(controller.showRetryButton.value),
            builder: (ctx) {
              return Row(
                key: ValueKey("btn-${ctx.showRetryButton.value}"),
                children: [
                  Expanded(
                    child: SolidButton(
                      buttonColor:
                          ctx.showRetryButton.value ? context.theme.textTheme.bodyLarge?.color : null,
                      text: ctx.showRetryButton.value ? "Cancel" : "Cancel Ride",
                      foregroundColor: ctx.showRetryButton.value
                          ? context.theme.scaffoldBackgroundColor
                          : Colors.black,
                      onTap: rideOptionsController.retryLoading.value
                          ? null
                          : () {
                              ctx.showRetryButton.value
                                  ? Get.back()
                                  : Get.toNamed(AppRoutes.getTripHelp());
                            },
                    ),
                  ),
                  if (ctx.showRetryButton.value) ...[
                    SizedBox(width: 15.w),
                    Expanded(
                      child: SolidButton(
                        isLoading: rideOptionsController.retryLoading.value,
                        text: "Retry",
                        buttonColor: AppColors.green19,
                        foregroundColor: Colors.white,
                        onTap: () {
                          rideOptionsController.bookRide(isRetry: true);
                        },
                      ),
                    ),
                  ]
                ],
              );
            },
          ),
        ],
      );
    });
  }
}
