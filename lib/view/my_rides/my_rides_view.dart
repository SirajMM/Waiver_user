import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/my_rides/my_rides_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';

import '../../backend/model/my_rides/my_rides_model.dart';
import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "My Rides"),
      body: GetX<MyRidesController>(
        builder: (controller) {
          if (controller.isLoading.value) {
            return const LoadingBarsAnimation();
          } else if (controller.isError.value) {
            return const ErrorPage();
          } else if (controller.ridesData.isEmpty) {
            return EmptyPage(
              text: "Empty rides",
            );
          } else {
            return ListView(
              controller: controller.scrollController,
              shrinkWrap: true,
              children: [
                ...controller.ridesData
                    .map((element) => MyRideWidget(
                          item: element,
                        ))
                    .toList(),
                GetX<MyRidesController>(builder: (controller) {
                  return controller.total == controller.ridesData.length
                      ? SizedBox.shrink()
                      : LoadingBarsAnimation(
                          height: 200,
                        );
                })
              ],
            );
          }
        },
      ),
    );
  }
}

class MyRideWidget extends StatelessWidget {
  final Result item;

  MyRideWidget({super.key, required this.item});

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
        double imageSize = width * 0.12;
        return Container(
          decoration: BoxDecoration(
              color: context.theme.cardColor,
              borderRadius: BorderRadius.circular(15)),
          margin: EdgeInsets.symmetric(horizontal: padding, vertical: 10.sp),
          padding: EdgeInsets.all(padding),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  AppNetworkImage(
                    imageUrl: item.driverProfileImage ?? "",
                    height: imageSize,
                    radius: 35,
                  ),
                  SizedBox(width: 20.sp),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                (item.driver?.isEmpty ?? false)
                                    ? "Driver Name Not Available"
                                    : item.driver ?? '',
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.driverId?.isNotEmpty ?? false)
                              Container(
                                height: 30.sp,
                                width: 30.sp,
                                decoration: BoxDecoration(
                                  color: AppColors.yellow230,
                                  shape: BoxShape.circle,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    controller.addAndRemoveFavorite(
                                        item, item.isFavDriver?.value ?? false);
                                  },
                                  child: Center(
                                    child: Obx(() {
                                      return (item.isFaveIconLoading?.value ??
                                              false)
                                          ? CupertinoActivityIndicator(
                                              color: AppColors.black,
                                            )
                                          : Icon(
                                              (item.isFavDriver?.value ?? false)
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              size: 20,
                                              color: AppColors.black,
                                            );
                                    }),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              item.rideType ?? "",
                              style: TextStyle(fontSize: 12.sp),
                            ),
                            SizedBox(width: 10.w),
                            Icon(
                              Icons.star_rate_rounded,
                              color: AppColors.yellow,
                            ),
                            Text(
                              item.rating ?? "0.0",
                              style: TextStyle(
                                  fontSize: 14.sp, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.sp),
              Divider(color: context.theme.dividerColor),
              SizedBox(height: 16.sp),
              Wrap(
                spacing: 8.sp,
                runSpacing: 8.sp,
                runAlignment: WrapAlignment.spaceBetween,
                children: [
                  _buildInfoIcon(
                      Icons.location_on_sharp, item.distance.toString() + "km"),
                  _buildInfoIcon(Icons.access_time_filled_outlined,
                      '${(item.duration! ~/ 60)} mins'),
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
              )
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
