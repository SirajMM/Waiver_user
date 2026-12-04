import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:waiver_user/controller/home/home_offers_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/widgets/offers_carousel.dart';
import 'package:waiver_user/view/home/widgets/recenter_button.dart';

import '../../../controller/home/home_controller.dart';

/// Idle-state home bottom sheet.
///
/// Normal mode: greeting, "Search Destination" field and offers carousel.
/// Pick-on-map mode: selected address + confirm button (unchanged flow).
class SearchDestination extends StatelessWidget {
  const SearchDestination({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const Recenter(),
        Container(
          decoration: BoxDecoration(
            color: AppColors.yellow230,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: .08),
                offset: const Offset(0, -2),
                blurRadius: 12,
              )
            ],
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25.r),
              topRight: Radius.circular(25.r),
            ),
          ),
          child: GetX<HomeController>(
            builder: (controller) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetHandle(),
                controller.choosingLcFromMap.value
                    ? _PickOnMapContent(controller: controller)
                    : const _IdleContent(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 11.h),
      child: Center(
        child: Container(
          width: 38.w,
          height: 3.5.h,
          decoration: BoxDecoration(
            color: AppColors.black.withValues(alpha: .22),
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
      ),
    );
  }
}

class _IdleContent extends StatelessWidget {
  const _IdleContent();

  void _openSearch() {
    final controller = Get.find<HomeController>();
    Get.toNamed(AppRoutes.getSelectLocations(), arguments: {'fromFav': false});
    controller.isFromFav.value = false;
    controller.driverType.value = "";
    controller.driverId.value = "";
  }

  @override
  Widget build(BuildContext context) {
    final offers = Get.find<HomeOffersController>();

    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            child: Obx(() {
              final name = offers.firstName.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'Welcome back' : 'Welcome back,',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                      color: AppColors.black,
                    ),
                  ),
                  if (name.isNotEmpty)
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 27.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        color: AppColors.black,
                      ),
                    ),
                ],
              );
            }),
          ),
          SizedBox(height: 18.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: _SearchField(onTap: _openSearch),
          ),
          const OffersCarousel(),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Search Destination',
      child: Material(
        color: const Color(0xFFFAF9EC),
        borderRadius: BorderRadius.circular(13.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13.r),
          child: SizedBox(
            height: 54.h,
            child: Row(
              children: [
                SizedBox(width: 17.w),
                Icon(Icons.search_rounded, size: 25.sp, color: AppColors.black),
                SizedBox(width: 10.w),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      'Search Destination',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.grey122,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Existing "choose location on map" content, kept as before.
class _PickOnMapContent extends StatelessWidget {
  const _PickOnMapContent({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.sp, 14.sp, 20.sp, 24.sp),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextFormField(
              readOnly: true,
              disabledColor: AppColors.white.withValues(alpha: .9),
              textColor: AppColors.grey122,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5.sp),
                  borderSide: BorderSide(color: context.theme.dividerColor)),
              placeHolder: '',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Icon(CupertinoIcons.map_pin_ellipse),
              ),
              controller: TextEditingController(
                  text: controller.isPickupLoc.value
                      ? controller.pickUpLocation.value?.name.value
                      : controller.destinationLocation.value?.name.value),
              header: ""),
          SizedBox(height: 10.sp),
          controller.locDetailsLoading.value
              ? Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: LinearProgressIndicator(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.grey122),
                  ),
                )
              : const SizedBox.shrink(),
          SizedBox(height: 10.sp),
          BlackButton(
            text: controller.isPickupLoc.value ? 'Confirm Pickup Location' : 'Confirm Destination',
            onTap: controller.locDetailsLoading.value
                ? null
                : () async {
                    // Tell the user right away if the pin is outside the service area.
                    if (controller.isPickupLoc.value && !await controller.ensurePickupInServiceArea()) {
                      return;
                    }
                    Get.toNamed(AppRoutes.getSelectLocations(), arguments: {'fromFav': false});
                  },
          ),
        ],
      ),
    );
  }
}
