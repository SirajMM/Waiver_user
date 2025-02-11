import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/plan_ride/plan_ride_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';

class PlanRideScreen extends StatelessWidget {
  const PlanRideScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find();
    final PlanRideController planRideController = Get.find();
    return Scaffold(
      appBar: CustomAppBar(title: "Plan a ride"),
      body: PopScope(
        onPopInvoked: (value) {
          homeController.selectedTripTypes.value = null;
        },
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 24.sp),
          shrinkWrap: true,
          children: [
            const SelectedLocation(),
            SizedBox(height: 10.sp),
            SolidButton(
                width: 230.sp,
                height: 45.sp,
                buttonColor: AppColors.white,
                borderColor: AppColors.grey93,
                onTap: () => Get.back(),
                prefixIcon: Image.asset(AppIcons.locationPinBlack),
                text: "Select Pickup on map"),
            SizedBox(
              height: 20.sp,
            ),
            PlacesList(),
            SizedBox(
              height: 10.sp,
            ),
            SolidButton(
                buttonColor: AppColors.yellow230,
                text: "Confirm Location",
                onTap: () => planRideController.confirmLocation())
          ],
        ),
      ),
    );
  }
}

class SelectedLocation extends StatelessWidget {
  const SelectedLocation({super.key});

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
            Container(
              width: 280.sp,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppTextFormField(
                    onChange: (location) {
                      homeController.pickUpLocation?.longitude.value = 0.0;
                      planRideController.isDestinationSelected = false;
                      planRideController.getSuggestion(
                        location: location,
                        isKeralaOnly: true,
                      );
                    },
                    controller: planRideController.controllerPickUp,
                    header: "",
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
                    onChange: (location) {
                      homeController.destinationLocation?.longitude.value = 0.0;
                      planRideController.isDestinationSelected = true;
                      planRideController.getSuggestion(location: location);
                    },
                    controller: planRideController.controllerDestination,
                    header: "",
                    border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(10.sp)),
                  )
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
      final PlanRideController planRideController = Get.find();
      return ListView(
        shrinkWrap: true,
        children: planRideController.placesList
            .map((location) => GestureDetector(
                  onTap: () =>
                      planRideController.selectLocation(location: location),
                  child: Container(
                      decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(color: AppColors.grey155))),
                      padding: EdgeInsets.symmetric(vertical: 10.sp),
                      child: Text(location.description ?? "")),
                ))
            .toList(),
      );
    });
  }
}
