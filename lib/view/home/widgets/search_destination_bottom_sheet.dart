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
import 'package:waiver_user/view/home/home_view.dart';

import '../../../controller/home/home_controller.dart';

class SearchDestination extends StatelessWidget {
  const SearchDestination({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        GetX<HomeController>(
          builder: (controller) {
            return controller.choosingLcFromMap.value
                ? SizedBox.shrink()
                : Recenter();
          },
        ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: context.theme.primaryColor,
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
              return ListView(
                shrinkWrap: true,
                children: [
                  AppTextFormField(
                      readOnly: true,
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
                          borderSide: BorderSide(color: AppColors.grey93)),
                      placeHolder: controller.choosingLcFromMap.value
                          ? ''
                          : "Search Destination",
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: controller.choosingLcFromMap.value
                            ? Icon(CupertinoIcons.map_pin_ellipse)
                            : SvgPicture.asset(
                                AppIcons.searchIcon,
                                color: AppColors.grey93,
                              ),
                      ),
                      controller: TextEditingController(
                          text: controller.choosingLcFromMap.value
                              ? controller.isPickupLoc.value
                                  ? controller.pickUpLocation?.name.value
                                  : controller.destinationLocation?.name.value
                              : ''),
                      header: ""),
                  SizedBox(height: 10.sp),
                  if (controller.choosingLcFromMap.value)
                    YellowButton(
                      text: controller.isPickupLoc.value
                          ? 'Confirm Pickup Location'
                          : 'Confirm Destination',
                      width: MediaQuery.sizeOf(context).width / 2,
                      onTap: () {
                        Get.toNamed(AppRoutes.getSelectLocations(),
                            arguments: {'fromFav': false});
                      },
                    )
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
