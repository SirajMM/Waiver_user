import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../backend/model/ride_option/ride_options_model.dart';
import '../../../controller/ride_option/ride_options_controller.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import 'initial_loading_bottomsheet.dart';

class TripTypeBottomSheet extends StatelessWidget {
  const TripTypeBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RideOptionsController>();
    // Same route-trace loader as the home sheet, instead of the old bars.
    return Obx(() => controller.isRideOptionsLoading.value
        ? const LoadingBottomSheet(message: 'Loading trip modes')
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
        final controller = Get.find<RideOptionsController>();
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackArrow(onTap: Get.back),
                  Text(
                    'Trip Modes',
                    style: context.theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(width: 30.w),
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
                      height: 30.h,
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
