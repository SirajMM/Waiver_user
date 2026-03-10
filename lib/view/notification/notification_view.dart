import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/notification/notification_model.dart';
import 'package:waiver_user/controller/notification/notification_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';

import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(title: "Notification"),
        body: GetX<NotificationController>(builder: (controller) {
          return controller.isLoading.value
              ? const LoadingBarsAnimation()
              : controller.isError.value
                  ? ErrorPage()
                  : controller.notification.isEmpty
                      ? EmptyPage(
                          text: "No Notification found",
                        )
                      : ListView(
                          controller: controller.scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 15.sp),
                          children: [
                            SizedBox(
                              height: 20.sp,
                            ),
                            Column(
                              children: controller.notification
                                  .map((notification) =>
                                      NotificationListingItem(notification: notification))
                                  .toList(),
                            ),
                            GetX<NotificationController>(builder: (controller) {
                              return controller.isListCompeted.value
                                  ? LoadingBarsAnimation(
                                      height: 200.sp,
                                    )
                                  : const SizedBox.shrink();
                            })
                          ],
                        );
        }));
  }
}

class NotificationListingItem extends StatelessWidget {
  final NotificationModel notification;

  const NotificationListingItem({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final icon = notification.notificationType == NotificationType.cashBack
        ? AppIcons.offers
        : notification.notificationType == NotificationType.payment
            ? AppIcons.wallet
            : AppIcons.notification;

    return Container(
      margin: EdgeInsets.only(bottom: 10.sp),
      padding: EdgeInsets.all(15.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(8.sp),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleWithIcon(
            height: 43.sp,
            color: AppColors.black,
            child: Image.asset(
              icon,
              color: AppColors.white,
              height: 25.sp,
            ),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title?.trim().isNotEmpty == true ? notification.title! : "Notification",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.sp),
                Text(
                  notification.content?.trim().isNotEmpty == true ? notification.content! : "",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.grey93,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
