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
                Column(
                  children: controller.ridesData
                      .map((element) => MyRideWidget(
                            item: element,
                          ))
                      .toList(),
                ),
                GetX<MyRidesController>(builder: (controller) {
                  return controller.total == controller.ridesData.length
                      ? SizedBox()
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
    DateTime dateTime = DateTime.parse(item.startTime.toString());
    String formattedDate =
        DateFormat('d MMM yyyy \'at\' h:mma').format(dateTime);
    return Container(
      decoration: BoxDecoration(
          // color: context.theme.indicatorColor.withOpacity(.5),
          color: context.theme.cardColor,
          borderRadius: BorderRadius.circular(15)),
      margin: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 10.sp),
      padding: EdgeInsets.all(16.sp),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppNetworkImage(
                imageUrl: item.driverProfileImage ?? "",
                height: 50.sp,
              ),
              SizedBox(
                width: 20.sp,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.driver ?? "No Driver Assigned",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w500),
                      ),
                      Icon(
                        Icons.star_rate_rounded,
                        color: AppColors.yellow,
                      ),
                      Text(
                        (0.0).toString(),
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  Text(
                    item.rideType ?? "",
                    style: TextStyle(
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),

              // GestureDetector(
              //   onTap: () {
              //     if (item..value == true) {
              //       MyRidesController.to.removeFavorite(item.driver ?? "");
              //     } else {
              //       MyRidesController.to.addFavorite(item.driver ?? "");
              //     }
              //     item.isFavourite.toggle(); // Toggle the value
              //   },
              //   child: Container(
              //     height: 30.sp,
              //     width: 30.sp,
              //     decoration: BoxDecoration(
              //       shape: BoxShape.circle,
              //       color: AppColors.yellow230,
              //     ),
              //     child: Center(
              //       child: Obx(
              //         () => Icon(
              //           item.isFavourite.value == true
              //               ? Icons.check
              //               : Icons.add,
              //         ),
              //       ),
              //     ),
              //   ),
              // )
            ],
          ),
          SizedBox(
            height: 16.sp,
          ),
          Divider(
            color: AppColors.grey229,
          ),
          SizedBox(
            height: 16.sp,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 30.sp,
                width: 30.sp,
                decoration: BoxDecoration(
                    color: context.theme.indicatorColor,
                    shape: BoxShape.circle),
                child: Center(
                  child: Icon(
                    size: 20,
                    Icons.location_on_sharp,
                    color: context.theme.primaryColor,
                  ),
                ),
              ),
              SizedBox(
                width: 8.sp,
              ),
              Text(
                item.distance.toString() + "km",
              ),
              SizedBox(
                width: 8.sp,
              ),
              Container(
                height: 30.sp,
                width: 30.sp,
                decoration: BoxDecoration(
                    color: context.theme.indicatorColor,
                    shape: BoxShape.circle),
                child: Center(
                  child: Icon(
                    Icons.access_time_filled_outlined,
                    size: 20,
                    color: context.theme.primaryColor,
                  ),
                ),
              ),
              SizedBox(
                width: 8.sp,
              ),
              Text(
                '${(item.duration! ~/ 60)} mins', // Ensure item.duration is in seconds and convert to minutes
              ),
              SizedBox(
                width: 8.sp,
              ),
              Container(
                height: 30.sp,
                width: 30.sp,
                decoration: BoxDecoration(
                    color: context.theme.indicatorColor,
                    shape: BoxShape.circle),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 20,
                  color: context.theme.primaryColor,
                ),
              ),
              SizedBox(
                width: 8.sp,
              ),
              Text(
                "₹${item.amount}",
              ),
            ],
          ),
          SizedBox(
            height: 16.sp,
          ),
          Row(
            children: [const Text("Date & Time : "), Text(formattedDate)],
          ),
          SizedBox(
            height: 16.sp,
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.sp),
              border: Border.all(color: AppColors.grey155, width: 1.5.sp),
            ),
            padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 15.sp),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  AppIcons.startAndStop,
                  height: 100.sp,
                ),
                // Use Expanded to make the Text widgets more flexible
                Expanded(
                  child: Container(
                    height: 80.sp,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.startLocation ?? "",
                          maxLines: 1,
                          style: TextStyle(fontSize: 14.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(
                          height: 14.sp,
                        ),
                        Container(
                          height: 1.5.sp,
                          width: double
                              .infinity, // Use double.infinity to take full width
                          color: AppColors.grey155.withOpacity(0.5),
                        ),
                        SizedBox(
                          height: 14.sp,
                        ),
                        Text(
                          item.endLocation ?? "",
                          maxLines: 1,
                          style: TextStyle(fontSize: 14.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
