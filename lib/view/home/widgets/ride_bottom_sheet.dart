import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../assets/icons.dart';
import '../../../controller/home/home_controller.dart';
import '../../../controller/home/home_offers_controller.dart';
import '../../../core/colors/app_colors.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/circle_with_icon.dart';
import '../../../core/constrains/get_storage_constants.dart';
import '../../../helper/router.dart';
import 'offers_carousel.dart';
import 'recenter_button.dart';
import 'price_breakdown_widget.dart';

class RideBottomSheet extends StatefulWidget {
  const RideBottomSheet({super.key});

  @override
  State<RideBottomSheet> createState() => _RideBottomSheetState();
}

class _RideBottomSheetState extends State<RideBottomSheet> {
  final HomeController _home = Get.find<HomeController>();
  final HomeOffersController _offers = Get.find<HomeOffersController>();
  late final Worker _rideDropWorker;

  @override
  void initState() {
    super.initState();
    // Section B banners are fetched once per ride, for the ride's drop point,
    // as soon as the ride sheet appears (even minimised), so they are ready
    // when the user expands it. The drop point comes with the ride details,
    // which can load after the sheet appears, hence the worker.
    _loadRideBanners(_home.rideDrop.value);
    _rideDropWorker = ever(_home.rideDrop, _loadRideBanners);
  }

  @override
  void dispose() {
    _rideDropWorker.dispose();
    super.dispose();
  }

  void _loadRideBanners(({String rideId, double? lat, double? long})? drop) {
    // A drop point left over from an earlier ride is ignored: the new ride's
    // details will set a fresh one.
    if (drop == null || drop.rideId != _home.rideID.value) return;
    _offers.loadRideBanners(drop.rideId, dropLat: drop.lat, dropLong: drop.long);
  }

  /// Ride states that show the "Explore" banners (until the trip ends).
  static bool _showsBanners(PassengerState state) =>
      state == PassengerState.waitingForDriver ||
      state == PassengerState.driverArrived ||
      state == PassengerState.goingToDestination;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10.sp),
          Recenter(),
          GetX<HomeController>(
            builder: (controller) {
              final isMinimized = controller.isRideSheetMinimized.value;

              return GestureDetector(
                onVerticalDragEnd: (details) {
                  if (details.primaryVelocity! > 0 && !isMinimized) {
                    controller.toggleRideSheet(); // Swipe down to minimize
                  } else if (details.primaryVelocity! < 0 && isMinimized) {
                    controller.toggleRideSheet(); // Swipe up to expand
                  }
                },
                onTap: () {
                  if (isMinimized) {
                    controller.toggleRideSheet();
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: isMinimized ? Get.width * 0.9 : Get.width,
                  margin: isMinimized ? EdgeInsets.only(bottom: 20.sp) : EdgeInsets.zero,
                  padding: EdgeInsets.only(
                    left: 20.sp,
                    right: 20.sp,
                    top: isMinimized ? 15.sp : 20.sp,
                    bottom: isMinimized ? 15.sp : 20.sp,
                  ),
                  decoration: BoxDecoration(
                    color: context.theme.primaryColor,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: .15),
                        offset: Offset(0, 4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                    borderRadius: isMinimized
                        ? BorderRadius.circular(30.sp)
                        : BorderRadius.vertical(top: Radius.circular(15.sp)),
                  ),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.bottomCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: isMinimized
                          ? _buildPillContent(context, controller)
                          : Column(
                              key: const ValueKey('expanded_sheet'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Center(
                                  child: GestureDetector(
                                    onTap: controller.toggleRideSheet,
                                    child: Container(
                                      width: 40.sp,
                                      height: 5.sp,
                                      margin: EdgeInsets.only(bottom: 15.sp),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(10.sp),
                                      ),
                                    ),
                                  ),
                                ),
                                // Banners lead the expanded sheet, above the ride status (CR-6.0.34-02).
                                if (_showsBanners(controller.passengerState.value))
                                  const OffersCarousel.ride(),
                                _buildTopHeader(context, controller),
                                SizedBox(height: 10.sp),
                                _buildDriverInfo(context, controller),
                                SizedBox(height: 8.sp),
                                _buildTripMetaRow(controller),
                                SizedBox(height: 12.sp),
                                _buildLocationSection(context, controller),
                                SizedBox(height: 12.sp),
                                _buildFooterSection(context, controller),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, HomeController controller) {
    if (controller.passengerState.value == PassengerState.waitingForDriver) {
      // Title and close share one row so the ✕ doesn't take a line of its own.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              "Your ${controller.tripType.value} will be arriving soon",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 10.sp),
          InkWell(onTap: () => Get.toNamed(AppRoutes.getTripHelp()), child: Icon(Icons.clear)),
        ],
      );
    } else if (controller.passengerState.value == PassengerState.driverArrived ||
        controller.passengerState.value == PassengerState.reachedDestination) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 190.sp,
            child: Text(
              "Your ride OTP is",
              textAlign: TextAlign.start,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ),
          Row(
            children: controller.otp
                .toString()
                .split("")
                .map(
                  (e) => Container(
                    margin: EdgeInsets.symmetric(horizontal: 2.sp),
                    alignment: Alignment.center,
                    width: 20.sp,
                    height: 25.sp,
                    decoration: BoxDecoration(
                      color: controller.passengerState.value == PassengerState.driverArrived
                          ? AppColors.yellow230
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(5.sp),
                      border: Border.all(
                        color: context.theme.tabBarTheme.indicatorColor!.withValues(alpha: .5),
                      ),
                    ),
                    child: Text(
                      e,
                      style: TextStyle(
                        color: controller.passengerState.value == PassengerState.driverArrived
                            ? AppColors.black
                            : null,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      );
    } else if (controller.passengerState.value == PassengerState.goingToDestination) {
      return Center(
        child: Text(
          "${controller.driverName} is taking you to your destination",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      );
    }
    return const SizedBox();
  }

  Widget _buildDriverInfo(BuildContext context, HomeController controller) {
    // The name takes all the width up to the rating and wraps to a second line
    // only when it doesn't fit. (An Expanded name next to a Spacer got only half
    // the free width, so short names wrapped early.)
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  controller.driverName.value,
                  style: TextStyle(fontSize: 20.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.sp),
              Icon(Icons.star, color: AppColors.yellow230, size: 20.sp),
              SizedBox(width: 6.sp),
              Text(controller.rating.value, style: TextStyle(fontSize: 20.sp)),
            ],
          ),
        ),
        SizedBox(width: 10.sp),
        GestureDetector(
          onTap: controller.makePhoneCall,
          child: CircleWithIcon(
            height: 40.sp,
            padding: EdgeInsets.all(5.sp),
            color: AppColors.yellow230,
            child: Icon(Icons.phone, color: AppColors.black, size: 22.sp),
          ),
        ),
      ],
    );
  }

  /// One line with the trip type (while a driver is assigned), ETA and
  /// distance, e.g. "Driver · ⏱ 5 min · 🛣 3.2 Km". Merged from two rows to
  /// keep the expanded sheet short.
  Widget _buildTripMetaRow(HomeController controller) {
    final state = controller.passengerState.value;
    final showsTripType = controller.tripType.value.isNotEmpty &&
        (state == PassengerState.waitingForDriver ||
            state == PassengerState.driverArrived ||
            state == PassengerState.goingToDestination);
    final textStyle = TextStyle(fontSize: 14.sp);
    return Row(
      children: [
        if (showsTripType) ...[
          Text("${controller.tripType}", style: textStyle),
          Text("  ·  ", style: textStyle),
        ],
        Icon(Icons.timelapse, size: 18.sp),
        SizedBox(width: 4.sp),
        Text(controller.duration.value, style: textStyle),
        SizedBox(width: 10.sp),
        Icon(Icons.add_road, size: 18.sp),
        SizedBox(width: 4.sp),
        Text("${controller.distance.value} Km", style: textStyle),
      ],
    );
  }

  Widget _buildLocationSection(BuildContext context, HomeController controller) {
    return Container(
      padding: EdgeInsets.all(10.sp),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.sp),
        border: Border.all(color: context.theme.tabBarTheme.indicatorColor!.withValues(alpha: .5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              SvgPicture.asset(AppIcons.currentLocationIcon, height: 22.sp),
              SvgPicture.asset(AppIcons.mapLine),
              SvgPicture.asset(AppIcons.pinLocationIcon, height: 22.sp),
            ],
          ),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.startLocation.value,
                  style: TextStyle(fontSize: 14.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: 6.sp),
                  height: 1.sp,
                  color: context.theme.tabBarTheme.indicatorColor!.withValues(alpha: .5),
                ),
                Text(
                  controller.endLocation.value,
                  style: TextStyle(fontSize: 14.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSection(BuildContext context, HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        PriceBreakdownWidget(
          amount: controller.amount.value,
          discount: controller.discountAmount.value,
          totalPayable: controller.totalPayable.value,
          // One "To pay" line; amount and discount on tap, to keep the sheet short.
          collapsible: true,
        ),
        SizedBox(height: 10.sp),
        YellowButton(onTap: controller.launchWhatsApp, text: "Help"),
      ],
    );
  }

  Widget _buildPillContent(BuildContext context, HomeController controller) {
    String statusText = "Ride in progress";

    if (controller.passengerState.value == PassengerState.waitingForDriver) {
      statusText = "Arriving soon • ${controller.duration.value}";
    } else if (controller.passengerState.value == PassengerState.driverArrived) {
      statusText = "Driver arrived";
    } else if (controller.passengerState.value == PassengerState.goingToDestination) {
      statusText = "Heading to destination • ${controller.duration.value}";
    } else if (controller.passengerState.value == PassengerState.reachedDestination) {
      statusText = "Destination reached";
    }

    return Row(
      key: const ValueKey('minimized_pill'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          // 👈 important
          child: Row(
            children: [
              CircleWithIcon(
                height: 40.sp,
                padding: EdgeInsets.all(8.sp),
                color: AppColors.yellow230,
                child: Image.asset(AppIcons.startAndStop),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (controller.driverName.isNotEmpty) ? controller.driverName.value : "Driver",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (controller.passengerState.value == PassengerState.driverArrived ||
            controller.passengerState.value == PassengerState.reachedDestination)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "OTP",
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.sp),
              Row(
                children: controller.otp
                    .toString()
                    .split("")
                    .map(
                      (e) => Container(
                        margin: EdgeInsets.symmetric(horizontal: 1.sp),
                        alignment: Alignment.center,
                        width: 18.sp,
                        height: 22.sp,
                        decoration: BoxDecoration(
                          color: AppColors.yellow230,
                          borderRadius: BorderRadius.circular(4.sp),
                          border: Border.all(
                            color: context.theme.tabBarTheme.indicatorColor!.withValues(alpha: .5),
                          ),
                        ),
                        child: Text(
                          e,
                          style: TextStyle(
                            color: AppColors.black,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
      ],
    );
  }
}
