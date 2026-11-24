import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/widgets/recenter_button.dart';

import '../../../controller/home/home_controller.dart';

class SearchDestination extends StatelessWidget {
  const SearchDestination({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        const Recenter(),
        Container(
          padding: EdgeInsets.only(
            left: 20.sp,
            right: 20.sp,
            top: 24.sp,
            bottom: 24.sp,
          ),
          decoration: BoxDecoration(
              color: AppColors.yellow230,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withValues(alpha: .1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.sp),
                topRight: Radius.circular(20.sp),
              )),
          child: GetX<HomeController>(
            builder: (controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextFormField(
                      readOnly: true,
                      disabledColor: AppColors.white.withValues(alpha: .9),
                      textColor: AppColors.grey122,
                      onTap: () {
                        if (!controller.choosingLcFromMap.value) {
                          Get.toNamed(AppRoutes.getSelectLocations(),
                              arguments: {'fromFav': false});
                          controller.isFromFav.value = false;
                          controller.driverType.value = "";
                          controller.driverId.value = "";
                        }
                      },
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5.sp),
                          borderSide:
                              BorderSide(color: context.theme.dividerColor)),
                      placeHolder: controller.choosingLcFromMap.value
                          ? ''
                          : "Search Destination",
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: controller.choosingLcFromMap.value
                            ? Icon(CupertinoIcons.map_pin_ellipse)
                            : SvgPicture.asset(
                                AppIcons.searchIcon,
                                height: 15,
                                color: AppColors.grey93,
                              ),
                      ),
                      controller: TextEditingController(
                          text: controller.choosingLcFromMap.value
                              ? controller.isPickupLoc.value
                                  ? controller.pickUpLocation.value?.name.value
                                  : controller
                                      .destinationLocation.value?.name.value
                              : ''),
                      header: ""),
                  SizedBox(height: 10.sp),
                  if (controller.choosingLcFromMap.value) ...[
                    controller.locDetailsLoading.value
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: LinearProgressIndicator(
                              backgroundColor:
                                  Theme.of(context).colorScheme.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.grey122,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                    SizedBox(height: 10.sp),
                    BlackButton(
                      text: controller.isPickupLoc.value
                          ? 'Confirm Pickup Location'
                          : 'Confirm Destination',
                      onTap: controller.locDetailsLoading.value
                          ? null
                          : () async {
                              // Tell the user right away if the pin is outside the service area.
                              if (controller.isPickupLoc.value &&
                                  !await controller
                                      .ensurePickupInServiceArea()) {
                                return;
                              }
                              Get.toNamed(AppRoutes.getSelectLocations(),
                                  arguments: {'fromFav': false});
                            },
                    ),
                  ]
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
