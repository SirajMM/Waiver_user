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

  @override
  Widget build(BuildContext context) {
    final MyRidesController controller = Get.find();
    DateTime dateTime = DateTime.parse(item.startTime.toString());
    String formattedDate =
        DateFormat('d MMM yyyy \'at\' h:mma').format(dateTime);
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double padding = width * 0.05;

        return Container(
          decoration: BoxDecoration(
              color: context.theme.cardColor,
              borderRadius: BorderRadius.circular(15)),
          margin: EdgeInsets.symmetric(horizontal: padding, vertical: 10.sp),
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              Wrap(
                spacing: 8.sp,
                runSpacing: 8.sp,
                runAlignment: WrapAlignment.spaceBetween,
                children: [
                  _buildInfoIcon(
                      Icons.location_on_sharp, item.distance.toString() + "km"),
                  // _buildInfoIcon(Icons.access_time_filled_outlined,
                  //     '${(item.duration! ~/ 60)} mins'),
                  SizedBox(height: 16.sp),
                  _buildInfoIcon(
                      Icons.account_balance_wallet_rounded, "₹${item.amount}"),
                ],
              ),
              SizedBox(height: 16.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      "Date & Time : $formattedDate",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.sp),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.sp),
                  border: Border.all(
                      color: context.theme.dividerColor, width: 1.5.sp),
                ),
                padding:
                    EdgeInsets.symmetric(horizontal: 8.sp, vertical: 15.sp),
                child: Row(
                  children: [
                    Image.asset(
                      AppIcons.startAndStop,
                      height: 80.sp,
                    ),
                    SizedBox(width: 8.sp),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.startLocation ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sp),
              Obx(() {
                return YellowButton(
                  text: 'Cancel Ride',
                  isLoading: item.isLoading.value,
                  onTap: () {
                    controller.cancelScheduledRide(data: item);
                  },
                  backgroundColor: AppColors.black,
                  forGroundColor: AppColors.white,
                );
              })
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
