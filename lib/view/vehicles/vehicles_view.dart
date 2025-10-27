import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/profile/profile_model.dart';
import 'package:waiver_user/controller/vehicles/vehicles_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/view/error_page/error_page.dart';

import '../../helper/upper_cas_alpha_numeric_formatter.dart';

class VehiclesScreen extends StatelessWidget {
  const VehiclesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Vehicles"),
      body: SafeArea(
        child: Obx(() {
          final controller = Get.find<VehiclesController>();

          if (controller.isLoading.value) {
            return const LoadingBarsAnimation();
          }

          if (controller.isError.value) {
            return const ErrorPage();
          }

          return Column(
            children: [
              Expanded(
                child: controller.vehicleData.isEmpty
                    ? const Center(child: Text("Add Vehicle"))
                    : ListView.builder(
                        itemCount: controller.vehicleData.length,
                        itemBuilder: (context, index) {
                          return VehicleWidget(item: controller.vehicleData[index]);
                        },
                      ),
              ),
              const AddNewVehicle(),
            ],
          );
        }),
      ),
    );
  }
}

class VehicleWidget extends StatelessWidget {
  final VehicleData item;

  VehicleWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final VehiclesController vehiclesController = Get.find();
    return Container(
        padding: EdgeInsets.all(16.sp),
        margin: EdgeInsets.only(right: 24.sp, left: 14.sp, bottom: 16.sp),
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? "",
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                    softWrap: true,
                  ),
                  Text(
                    item.registrationNumber ?? "" + " - " + item.vehicleType.toString(),
                    style: TextStyle(
                      fontSize: 12.sp,
                    ),
                    softWrap: true,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => vehiclesController.removeVehicle(item),
              child: Container(
                height: 25.sp,
                width: 25.sp,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.black,
                ),
                child: Obx(() {
                  return Center(
                      child: item.isDeleteButtonLoading.value
                          ? CupertinoActivityIndicator(
                              color: AppColors.white,
                              radius: 7.5.r,
                            )
                          : Icon(
                              Icons.delete_outline,
                              size: 17.sp,
                              color: AppColors.white,
                            ));
                }),
              ),
            ),
            // GestureDetector(onTap: () {
            //   vehiclesController.removeVehicle(item);
            // }, child: Obx(() {
            //   return item.isDeleteButtonLoading.value
            //       ? CupertinoActivityIndicator()
            //       : Icon(Icons.cancel);
            // })),
          ],
        ));
  }
}

class AddNewVehicle extends StatelessWidget {
  const AddNewVehicle({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.bottomSheet(
          AddVehicleBottomSheet(),
          isScrollControlled: true,
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        height: 57.sp,
        width: 300.sp,
        decoration: BoxDecoration(
            color: context.theme.primaryColor,
            border: Border.all(color: context.theme.dividerColor),
            borderRadius: BorderRadius.circular(10)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              height: 30.sp,
              width: 30.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.yellow230,
              ),
              child: Center(
                child: Icon(
                  Icons.add,
                  color: AppColors.black,
                ),
              ),
            ),
            Text(
              "Add New Vehicle",
              style: TextStyle(fontSize: 16.sp),
            ),
            Container(
                padding: EdgeInsets.only(right: 8.sp),
                child: SvgPicture.asset(AppIcons.arrowRight, color: context.theme.iconTheme.color)),
          ],
        ),
      ),
    );
  }
}

class AddVehicleBottomSheet extends StatelessWidget {
  const AddVehicleBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final VehiclesController vehiclesController = Get.find();

    Widget verticalSpace(double height) => SizedBox(height: height.sp);

    return Container(
      width: Get.width,
      padding: EdgeInsets.all(24.sp),
      decoration: BoxDecoration(
        color: context.theme.primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Add Vehicle Details",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20.sp),
            ),
            verticalSpace(16),
            AppTextFormField(
              header: '',
              controller: vehiclesController.controllerVehicleBrand,
              placeHolder: "Vehicle Brand",
            ),
            verticalSpace(16),
            AppTextFormField(
              header: '',
              textCapitalization: TextCapitalization.characters,
              controller: vehiclesController.controllerRegistrationNumber,
              placeHolder: "Vehicle Registration Number",
              maxLength: 10,
              inputFormatters: [UpperCaseAlphaNumericFormatter()],
            ),
            verticalSpace(16),
            AppDropDownFormField(
              placeHolder: "Vehicle Type",
              onChange: (vehicleType) {
                vehiclesController.selectedVehicleType = vehicleType;
                vehiclesController.selectedVehicleId = vehicleType?.id;
              },
              value: vehiclesController.selectedVehicleType,
              itemList: vehiclesController.vehicleTypes,
              label: (vehicleType) => vehicleType.name,
            ),
            verticalSpace(16),
            AppDropDownFormField(
              placeHolder: "Vehicle Transmission Type",
              onChange: (vehicleTransmissionType) {
                vehiclesController.selectedTransmissionType = vehicleTransmissionType;
                vehiclesController.selectedTransmissionId = vehicleTransmissionType?.id;
              },
              value: vehiclesController.selectedTransmissionType,
              itemList: vehiclesController.transmissionTypes,
              label: (transmissionType) => transmissionType.name,
            ),
            verticalSpace(27),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 30.sp,
                  color: AppColors.grey93,
                ),
                SizedBox(width: 10.sp),
                Expanded(
                  child: Text(
                    'Why adding vehicle? Waiver reminds of\n document expiry',
                    style: TextStyle(color: AppColors.grey93),
                  ),
                ),
              ],
            ),
            verticalSpace(24),
            GestureDetector(
              onTap: vehiclesController.addVehicle,
              child: Obx(() {
                return GreenButton(isLoading: vehiclesController.isLoading.value, text: "Register");
              }),
            ),
          ],
        ),
      ),
    );
  }
}
