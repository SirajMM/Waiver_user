import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waiver_user/assets/icons.dart';

import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/plan_ride/plan_ride_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';

import '../../helper/debouncer.dart';

class PlanRideScreen extends StatelessWidget {
  const PlanRideScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find();

    return Scaffold(
      appBar: CustomAppBar(
        title: "Plan a ride",
        onBackTap: () => homeController.choosingLcFromMap.value = false,
      ),
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          homeController.selectedTripTypes.value = null;
          homeController.choosingLcFromMap.value = false;
        },
        child: GetX<PlanRideController>(
          builder: (pController) {
            return Stack(
              children: [
                ListView(
                  padding: EdgeInsets.symmetric(horizontal: 24.sp),
                  shrinkWrap: true,
                  children: [
                    const SelectedLocation(),
                    SizedBox(height: 10.sp),
                    if (!homeController.isFromFav.value)
                      SolidButton(
                          // width: 255.w,
                          height: 35.h,
                          buttonColor: AppColors.white,
                          borderColor: AppColors.grey93,
                          onTap: pController.selectLocationFromMap,
                          prefixIcon: Icon(Icons.location_searching,
                              color: AppColors.black),
                          text: "Choose Location From Map"),
                    SizedBox(height: 10.sp),
                    if (pController.placesList.isNotEmpty ||
                        pController.isSuggestionLoading.value)
                      PlacesList(),
                    SizedBox(
                      height: pController.placesList.isNotEmpty ? 10.sp : 0,
                    ),
                    SolidButton(
                      buttonColor: AppColors.yellow230,
                      text: "Confirm Location",
                      onTap: pController.confirmLocation,
                    )
                  ],
                ),
                if (pController.isLoading.value)
                  Container(
                    color: Colors.black26,
                    child: Center(
                      child: CupertinoActivityIndicator(
                        color: AppColors.yellow230,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class SelectedLocation extends StatefulWidget {
  const SelectedLocation({super.key});

  @override
  State<SelectedLocation> createState() => _SelectedLocationState();
}

final Debouncer _debouncer = Debouncer(milliseconds: 500);

class _SelectedLocationState extends State<SelectedLocation> {
  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find();
    final PlanRideController planRideController = Get.find();
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.sp),
            border: Border.all(color: AppColors.grey155)),
        child: Row(
          children: [
            SizedBox(width: 10),
            Column(
              children: [
                SvgPicture.asset(
                  AppIcons.currentLocationIcon,
                  height: 30.sp,
                ),
                SvgPicture.asset(AppIcons.mapLine),
                SvgPicture.asset(
                  AppIcons.pinLocationIcon,
                  height: 30.sp,
                )
              ],
            ),
            Flexible(
              // width: 280.sp,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppTextFormField(
                    focusNode: planRideController.pickupLocFocusNode,
                    placeHolder: 'Enter Pickup Location',
                    onChange: (location) {
                      _debouncer.run(
                        () {
                          homeController.pickUpLocation.value = null;
                          planRideController.isDestinationSelected = false;
                          planRideController.getSuggestion(
                            location: location,
                            restrictToServiceArea: true,
                          );
                        },
                      );
                    },
                    controller: planRideController.controllerPickUp,
                    header: "",
                    suffixIcon: GetBuilder<PlanRideController>(builder: (ctx) {
                      return planRideController.pickupLocFocusNode.hasFocus &&
                              planRideController
                                  .controllerPickUp.text.isNotEmpty
                          ? InkWell(
                              onTap: () =>
                                  planRideController.controllerPickUp.clear(),
                              child: CircleAvatar(
                                  radius: 13,
                                  backgroundColor: context.theme.iconTheme.color
                                      ?.withValues(alpha: .8),
                                  child: Icon(
                                    Icons.clear,
                                    size: 16.0,
                                    color: context.theme.cardColor,
                                  )))
                          : SizedBox.shrink();
                    }),
                    border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(10.sp)),
                  ),
                  Container(
                    color: AppColors.grey155,
                    width: 280.sp,
                    height: 1.sp,
                  ),
                  AppTextFormField(
                      focusNode: planRideController.dropLocFocusNode,
                      placeHolder: 'Enter Drop off Location',
                      onChange: (location) {
                        _debouncer.run(
                          () {
                            homeController.destinationLocation.value = null;
                            planRideController.isDestinationSelected = true;
                            planRideController.getSuggestion(
                                location: location);
                          },
                        );
                      },
                      controller: planRideController.controllerDestination,
                      header: "",
                      border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(10.sp)),
                      suffixIcon:
                          GetBuilder<PlanRideController>(builder: (ctx) {
                        return planRideController.dropLocFocusNode.hasFocus &&
                                planRideController
                                    .controllerDestination.text.isNotEmpty
                            ? InkWell(
                                onTap: () => planRideController
                                    .controllerDestination
                                    .clear(),
                                child: CircleAvatar(
                                    radius: 13,
                                    backgroundColor:
                                        context.theme.iconTheme.color,
                                    child: Icon(
                                      Icons.clear,
                                      size: 16.0,
                                      color: context.theme.cardColor,
                                    )))
                            : SizedBox.shrink();
                      }))
                ],
              ),
            ),
          ],
        ));
  }
}

class PlacesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetX<PlanRideController>(builder: (controller) {
      return controller.isSuggestionLoading.value
          ? _buildShimmerList()
          : ListView(
              shrinkWrap: true,
              children: controller.placesList
                  .map((location) => GestureDetector(
                        onTap: () =>
                            controller.selectLocation(location: location),
                        child: Container(
                            decoration: BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: AppColors.grey155))),
                            padding: EdgeInsets.symmetric(vertical: 10.sp),
                            child: Text(location.description ?? "")),
                      ))
                  .toList(),
            );
    });
  }

  Widget _buildShimmerList() {
    bool isDarkMode = Get.isDarkMode;

    return ListView.builder(
      shrinkWrap: true,
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 12.sp),
          child: Shimmer.fromColors(
            baseColor: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
            highlightColor: isDarkMode ? Colors.grey[500]! : Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 16.sp,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey[800] : Colors.white,
                    borderRadius: BorderRadius.circular(4.sp),
                  ),
                ),
                SizedBox(height: 3.sp),
              ],
            ),
          ),
        );
      },
    );
  }
}
