import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:waiver_user/backend/model/scheduled_rides/scheduled_ride_model.dart';

import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import '../../../assets/icons.dart';
import '../../../controller/my_rides/my_rides_controller.dart';

class ScheduledRideWidget extends StatelessWidget {
  final ScheduledRideData item;

  ScheduledRideWidget({super.key, required this.item});

  Map<String, dynamic> getStatusProperties(String? status) {
    switch (status?.toUpperCase()) {
      case 'RRSD' || 'CRSD' || 'CAD':
        return {
          'text': 'Cancelled',
          'color': Colors.red.shade100,
          'textColor': Colors.red.shade700,
        };
      case 'ERSD':
        return {
          'text': 'Expired',
          'color': Colors.red.shade100,
          'textColor': Colors.red.shade700,
        };

      case 'ARSD':
        return {
          'text': 'Scheduled',
          'color': Colors.green.shade100,
          'textColor': Colors.green.shade700,
        };
      case 'COD':
        return {
          'text': 'Completed',
          'color': Colors.green.shade100,
          'textColor': Colors.green.shade700,
        };
      case 'SCD':
      default:
        return {
          'text': 'Scheduled',
          'color': Colors.orange.shade100,
          'textColor': Colors.orange.shade700,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final MyRidesController controller = Get.find();
    // DateTime dateTime = DateTime.parse(item.startTime.toString());
    // String formattedDate =
    //     DateFormat('d MMM yyyy \'at\' h:mma').format(dateTime);

    String formatISTTime(String startTime) {
      DateTime dateTime = DateTime.parse(startTime).toLocal();
      String formattedDate = DateFormat('d MMM yyyy \'at\' h:mm a').format(dateTime);
      return formattedDate;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double padding = width * 0.05;

        return Container(
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          margin: EdgeInsets.symmetric(horizontal: padding, vertical: 10.sp),
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GetX<MyRidesController>(
                    builder: (controller) {
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
                        decoration: BoxDecoration(
                          color: getStatusProperties(item.rideStatus?.value)['color'],
                          borderRadius: BorderRadius.circular(20.sp),
                        ),
                        child: Text(
                          getStatusProperties(item.rideStatus?.value)['text'],
                          style: TextStyle(
                            color: getStatusProperties(item.rideStatus?.value)['textColor'],
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                      );
                    },
                  ),
                  Flexible(
                    child: Text(
                      formatISTTime(item.startTime.toString()),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                        color: context.theme.textTheme.titleMedium?.color,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoIcon(
                    Icons.location_on_sharp,
                    "${item.distance} km",
                  ),
                  _buildInfoIcon(
                    Icons.account_balance_wallet_rounded,
                    "₹${item.amount}",
                  ),
                ],
              ),
              SizedBox(height: 20.sp),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.sp),
                  border: Border.all(
                    color: context.theme.dividerColor,
                    width: 1.5.sp,
                  ),
                  color: context.theme.colorScheme.surface,
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 20.sp),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppIcons.startAndStop,
                      height: 85.sp,
                    ),
                    SizedBox(width: 14.sp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.startLocation ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: context.theme.textTheme.titleMedium?.color,
                            ),
                          ),
                          SizedBox(height: 14.sp),
                          Container(
                            height: 1.5.sp,
                            width: double.infinity,
                            color: context.theme.dividerColor,
                          ),
                          SizedBox(height: 14.sp),
                          Text(
                            item.endLocation ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: context.theme.textTheme.titleMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.sp),
              Obx(() {
                if (item.rideStatus!.value == "SCD")
                  return YellowButton(
                    text: 'Cancel Ride',
                    height: 44,
                    isLoading: item.isLoading.value,
                    onTap: () {
                      controller.cancelScheduledRide(data: item);
                    },
                    backgroundColor: AppColors.black,
                    forGroundColor: AppColors.white,
                    fontSize: 16.sp,
                  );
                return SizedBox.shrink();
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoIcon(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 25.sp,
          width: 25.sp,
          decoration: BoxDecoration(
            color: Get.context!.theme.iconTheme.color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              size: 20,
              color: Get.context!.theme.primaryColor,
            ),
          ),
        ),
        SizedBox(width: 6.sp),
        Text(text, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
