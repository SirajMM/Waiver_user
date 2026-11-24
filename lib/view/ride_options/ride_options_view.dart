import 'package:bottom_picker/bottom_picker.dart';
import 'package:bottom_picker/resources/arrays.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/model/ride_option/ride_options_model.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/validators.dart';

import '../../backend/model/profile/profile_model.dart';
import '../../controller/home/home_controller.dart';
import '../../helper/upper_cas_alpha_numeric_formatter.dart';

class RideOptionsScreen extends StatelessWidget {
  const RideOptionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Ride Options"),
        body: SafeArea(
          bottom: true,
          child: GetX<RideOptionsController>(builder: (controller) {
            return controller.isLoading.value
                ? LoadingBarsAnimation()
                : ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 24.sp),
                    children: [
                      Column(
                        children: controller.tripModes
                            .map((tripMode) =>
                                TripModeListingOptions(tripMode: tripMode))
                            .toList(),
                      ),
                    ],
                  );
          }),
        ));
  }
}

class ConfirmBookingBottomSheet extends StatelessWidget {
  const ConfirmBookingBottomSheet({super.key});

  // final String tripType;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.theme.primaryColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.sp),
          topRight: Radius.circular(10.sp),
        ),
      ),
      child: GetX<HomeController>(
        builder: (controller) {
          if (controller.isRideOptionsLoading.value) {
            return LoadingBarsAnimation();
          }

          final rideOptions = controller.rideOptions;
          final selectedRideOption = controller.selectedRideOption.value;

          return SafeArea(
              bottom: true,
              top: false,
              child: ListView(
                padding:
                    EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
                shrinkWrap: true,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BackArrow(onTap: Get.back),
                      Text(
                        'Estimated Pricing',
                        style: context.theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(width: 30.w),
                    ],
                  ),
                  SizedBox(height: 20.sp),
                  if (rideOptions.isEmpty)
                    Center(
                      child: Text(
                        "Pricing not available",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w600),
                      ),
                    )
                  else
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: rideOptions
                          .map((rideOption) => RideOptionsListingContainer(
                              rideOption: rideOption))
                          .toList(),
                    ),
                  SizedBox(height: 20.sp),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      YellowButton(
                        text: "Book Now",
                        width: 160.sp,
                        onTap: () {
                          final rideOptionsController =
                              Get.find<RideOptionsController>();
                          rideOptionsController.isSchedule = false;

                          if (selectedRideOption?.type ==
                              DriverTypes.chauffeur) {
                            rideOptionsController.getVehicles();

                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (BuildContext context) {
                                return SelectVehicleBottomSheett();
                              },
                            );
                          } else {
                            rideOptionsController.bookRide();
                          }
                        },
                      ),
                      SolidButton(
                        text: "Schedule",
                        buttonColor: AppColors.black,
                        style:
                            TextStyle(color: AppColors.white, fontSize: 16.sp),
                        width: 160.sp,
                        onTap: () => Get.bottomSheet(SchedulePopUp(),
                            isScrollControlled: true),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.sp),
                ],
              ));
        },
      ),
    );
  }
}

class PaymentMethodBottomSheet extends StatelessWidget {
  const PaymentMethodBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final RideOptionsController rideOptionsController = Get.find();
    return Container(
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      child: GetX<HomeController>(builder: (controller) {
        return controller.isRideOptionsLoading.value ||
                rideOptionsController.isRideOptionsLoading.value
            ? LoadingBarsAnimation(height: 200)
            : SafeArea(
                bottom: true,
                top: false,
                child: ListView(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.sp, vertical: 10.sp),
                  shrinkWrap: true,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        BackArrow(
                          onTap: () => Get.back(),
                        ),
                        Text(
                          'Payment Methods',
                          style: context.theme.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(width: 30.w),
                      ],
                    ),
                    SizedBox(
                      height: 20.sp,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ...rideOptionsController.paymentOption
                            .map(
                              (paymentOption) => PaymentOptionsListingContainer(
                                paymentOption: paymentOption,
                              ),
                            )
                            .toList(),
                        SizedBox(
                          height: 20.sp,
                        ),
                      ],
                    ),
                  ],
                ));
      }),
    );
  }
}

class RideOptionsListingContainer extends StatelessWidget {
  final RideOptionsData rideOption;

  const RideOptionsListingContainer({
    Key? key,
    required this.rideOption,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find();
    return GestureDetector(onTap: () {
      print(rideOption.type);
      homeController.selectedRideOption.value = rideOption;
      homeController.selectedTripTypes.value = (rideOption.type == "CHR")
          ? homeController.tripTypes.firstOrNull
          : homeController.tripTypes.lastOrNull;
      print(homeController.selectedTripTypes.value?.text);
    }, child: GetX<HomeController>(builder: (controller) {
      return Container(
        margin: EdgeInsets.only(bottom: 20.sp),
        padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
        decoration: BoxDecoration(
          color: controller.selectedRideOption.value == rideOption
              ? AppColors.yellow230
              : context.theme.primaryColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: controller.selectedRideOption.value == rideOption
                  ? AppColors.black
                  : context.theme.dividerColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
                width: 43.sp,
                child: AppNetworkImage(
                  imageUrl: rideOption.image ?? "",
                )),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rideOption.name ?? "",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: controller.selectedRideOption.value == rideOption
                            ? AppColors.black
                            : null),
                  ),
                  Text(
                    rideOption.subtext ?? "",
                    style: TextStyle(
                        fontSize: 12,
                        color: controller.selectedRideOption.value == rideOption
                            ? AppColors.black10
                            : null),
                  )
                ],
              ),
            ),
            const SizedBox(width: 13),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "₹ " + (rideOption.cost ?? 0).toStringAsFixed(2).toString(),
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: controller.selectedRideOption.value == rideOption
                          ? AppColors.black
                          : null),
                ),
                Text(
                  AppConstants.formatSecondsToHrAndMin(
                      rideOption.duration ?? 0),
                  style: TextStyle(
                      fontSize: 12,
                      color: controller.selectedRideOption.value == rideOption
                          ? AppColors.black10
                          : null),
                )
              ],
            )
          ],
        ),
      );
    }));
  }
}

class PaymentOptionsListingContainer extends StatelessWidget {
  final PaymentMethodData paymentOption;

  const PaymentOptionsListingContainer({
    Key? key,
    required this.paymentOption,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final RideOptionsController rideOptionsController = Get.find();
    return GestureDetector(
        onTap: () => rideOptionsController.paymentSelection(paymentOption),
        child: GetX<HomeController>(builder: (controller) {
          return Container(
            margin: EdgeInsets.only(bottom: 20.sp),
            padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 16.sp),
            decoration: BoxDecoration(
              color: rideOptionsController.selectedPaymentMethod.value ==
                      paymentOption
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
                  child: Icon(
                    paymentOption.name == "Pay Driver"
                        ? Icons.currency_rupee
                        : Icons.credit_card,
                    color: rideOptionsController.selectedPaymentMethod.value ==
                            paymentOption
                        ? Colors.black
                        : null,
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
                        color:
                            rideOptionsController.selectedPaymentMethod.value ==
                                    paymentOption
                                ? Colors.black
                                : null,
                      ),
                    ),
                    Text(
                      paymentOption.subtext ?? "",
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            rideOptionsController.selectedPaymentMethod.value ==
                                    paymentOption
                                ? Colors.black
                                : null,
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

class TripModeListingOptions extends StatelessWidget {
  final TripsModeModel tripMode;

  TripModeListingOptions({required this.tripMode});

  @override
  Widget build(BuildContext context) {
    final RideOptionsController rideOptionsController = Get.find();
    return GestureDetector(
      onTap: () => rideOptionsController.selectTripMode(tripMode),
      child: Container(
        padding: EdgeInsets.all(10.sp),
        margin: EdgeInsets.only(bottom: 20.sp),
        decoration: BoxDecoration(
            color: context.theme.primaryColor,
            borderRadius: BorderRadius.circular(10.sp),
            border: Border.all(color: context.theme.dividerColor)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tripMode.text,
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                Text(
                  tripMode.subText,
                  style: TextStyle(fontSize: 12.sp),
                ),
              ],
            ),
            GetX<RideOptionsController>(builder: (controller) {
              return Container(
                padding: EdgeInsets.all(2.sp),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: context.theme.tabBarTheme.indicatorColor!)),
                child: Container(
                  height: 15.sp,
                  width: 15.sp,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.selectedTripMode.value == tripMode
                          ? context.theme.tabBarTheme.indicatorColor
                          : context.theme.primaryColor),
                ),
              );
            })
          ],
        ),
      ),
    );
  }
}

class SelectVehicleBottomSheett extends StatelessWidget {
  const SelectVehicleBottomSheett({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<RideOptionsController>(
      builder: (controller) {
        if (controller.isVehicleLoading.value) {
          return Container(
            padding: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 15.sp),
            decoration: BoxDecoration(
              color: context.theme.primaryColor,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10.sp),
                topLeft: Radius.circular(10.sp),
              ),
            ),
            child: LoadingBarsAnimation(height: 300),
          );
        }

        return Container(
          padding: EdgeInsets.only(
            left: 15.sp,
            right: 15.sp,
            top: 10.sp,
            bottom: MediaQuery.paddingOf(context).bottom + 10.sp,
          ),
          decoration: BoxDecoration(
            color: context.theme.primaryColor,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(10.sp),
              topLeft: Radius.circular(10.sp),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackArrow(onTap: Get.back),
                  Expanded(
                    flex: 12,
                    child: Text(
                      "Select Vehicle",
                      textAlign: TextAlign.center,
                      style: context.theme.textTheme.titleLarge,
                    ),
                  ),
                  Spacer()
                ],
              ),
              SizedBox(height: 10.sp),
              Flexible(
                child: controller.vehicles.isEmpty
                    ? Text(
                        "No vehicles available.Add a Vehicle to continue",
                        style: TextStyle(
                            fontSize: 13.sp, fontWeight: FontWeight.w300),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: controller.vehicles
                            .map((vehicle) => VehicleListing(vehicle: vehicle))
                            .toList(),
                      ),
              ),
              BlackButton(
                onTap: () => Get.bottomSheet(AddVehicleBottomSheet(),
                    isScrollControlled: true),
                suffixIcon: Icon(
                  Icons.arrow_forward_ios_rounded,
                ),
                prefixIcon: CircleWithIcon(
                  child: Icon(
                    Icons.add,
                    color: AppColors.black,
                  ),
                  color: AppColors.yellow230,
                  height: 30,
                ),
                text: "Add New Vehicle",
              ),
              SizedBox(height: 20.sp),
              SolidButton(
                text: "Continue",
                isLoading: controller.isContinueButtonLoading.value,
                onTap: () => controller.bookRide(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VehicleListing extends StatelessWidget {
  final VehicleData vehicle;

  VehicleListing({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final RideOptionsController rideOptionsController = Get.find();
    return GestureDetector(
      onTap: () => rideOptionsController.selectedVehicle.value = vehicle,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.sp),
        height: 67.sp,
        decoration: BoxDecoration(
            color: context.theme.cardColor.withValues(alpha: 0.6),
            border: Border.all(color: context.theme.dividerColor),
            borderRadius: BorderRadius.circular(10)),
        padding: EdgeInsets.symmetric(
          horizontal: 16.sp,
        ),
        child: Row(
          children: [
            GetX<RideOptionsController>(builder: (controller) {
              return Container(
                padding: EdgeInsets.all(2.sp),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: context.theme.tabBarTheme.indicatorColor!)),
                child: Container(
                  height: 15.sp,
                  width: 15.sp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.selectedVehicle.value == vehicle
                        ? context.theme.tabBarTheme.indicatorColor
                        : context.theme.primaryColor,
                  ),
                ),
              );
            }),
            SizedBox(
              width: 15.sp,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.name ?? "",
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
                    softWrap: true,
                  ),
                  Text(
                    vehicle.registrationNumber.toString(),
                    softWrap: true,
                  )
                ],
              ),
            )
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
    final RideOptionsController rideOptionsController = Get.find();
    return Container(
      width: Get.width,
      padding: EdgeInsets.only(
        left: 24.sp,
        right: 24.sp,
        top: 24.sp,
        bottom: MediaQuery.paddingOf(context).bottom + 24.sp,
      ),
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.circular(10)),
      child: Form(
        key: rideOptionsController.addNewVehicleFormKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text("Add Vehicle Details",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20.sp)),
            SizedBox(
              height: 16.sp,
            ),
            AppTextFormField(
              controller: rideOptionsController.controllerVehicleBrand,
              header: "",
              validator: (value) => Validators.isEmpty(value: value),
              placeHolder: "Vehicle Brand",
            ),
            SizedBox(
              height: 16.sp,
            ),
            AppTextFormField(
              controller: rideOptionsController.controllerRegistrationNumber,
              textCapitalization: TextCapitalization.characters,
              header: "",
              inputFormatters: [UpperCaseAlphaNumericFormatter()],
              validator: (value) => Validators.isEmpty(value: value),
              maxLength: 10,
              placeHolder: "Vehicle Registration Number",
            ),
            SizedBox(
              height: 16.sp,
            ),
            AppDropDownFormField(
                placeHolder: "Vehicle Type",
                onChange: (vehicleType) {
                  rideOptionsController.selectedVehicleType = vehicleType;
                },
                validator: (value) => Validators.isEmpty(value: value?.name),
                value: rideOptionsController.selectedVehicleType,
                itemList: rideOptionsController.vehicleTypes,
                label: (vehicleType) => vehicleType.name),
            SizedBox(
              height: 16.sp,
            ),
            AppDropDownFormField(
                placeHolder: "Vehicle Transmission Type",
                onChange: (vehicleTransmissionType) {
                  rideOptionsController.selectedTransmission =
                      vehicleTransmissionType;
                },
                validator: (value) => Validators.isEmpty(value: value?.name),
                value: rideOptionsController.selectedTransmission,
                itemList: rideOptionsController.transmissionTypes,
                label: (transmissionType) => transmissionType.name),
            SizedBox(
              height: 27.sp,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  size: 30.sp,
                  color: AppColors.grey93,
                  Icons.info_outline,
                ),
                SizedBox(
                  width: 10.sp,
                ),
                Text(
                  'Why adding vehicle?" Waiver reminds of\n document expiry',
                  style: TextStyle(color: AppColors.grey93),
                ),
              ],
            ),
            SizedBox(
              height: 24.sp,
            ),
            GetX<RideOptionsController>(builder: (controller) {
              return GreenButton(
                  onTap: () => rideOptionsController.addVehicle(),
                  isLoading: controller.isAddVehicleLoading.value,
                  text: "Register");
            })
          ],
        ),
      ),
    );
  }
}

class SchedulePopUp extends StatelessWidget {
  const SchedulePopUp({Key? key});

  @override
  Widget build(BuildContext context) {
    final RideOptionsController rideOptionsController = Get.find();
    final HomeController homeController = Get.find();

    final DateTime now = DateTime.now();
    final DateTime minAllowedTime = now.add(const Duration(hours: 3));

    return BottomPicker.dateTime(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      headerBuilder: (context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Pick a Date and Time"),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Get.back(),
          ),
        ],
      ),
      pickerThemeData: CupertinoTextThemeData(
        dateTimePickerTextStyle: TextStyle(
          color: context.theme.textTheme.bodyMedium?.color,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      buttonStyle: BoxDecoration(
        color: AppColors.yellow230,
        borderRadius: BorderRadius.circular(8),
      ),
      buttonWidth: 327.sp,
      buttonPadding: 15.sp,
      buttonContent: Center(
        child: Text(
          "Confirm",
          style: TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.w600,
            fontSize: 16.sp,
          ),
        ),
      ),
      onChange: (p0) {
        HapticFeedback.selectionClick();
      },
      onSubmit: (date) async {
        rideOptionsController.isSchedule = true;
        rideOptionsController.bookingTime = date;

        if (homeController.selectedRideOption.value?.type ==
            DriverTypes.chauffeur) {
          rideOptionsController.getVehicles();
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (BuildContext context) {
                return SelectVehicleBottomSheett();
              },
            );
          });
        } else {
          rideOptionsController.bookRide();
        }
        HapticFeedback.selectionClick();
      },
      minDateTime: minAllowedTime,
      maxDateTime: now.add(const Duration(days: 2)),
      initialDateTime: minAllowedTime,
    );
  }
}
