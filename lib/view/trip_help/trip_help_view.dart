import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/model/trip_help/trip_help_model.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/trip_help/trip_help_controller.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';

import '../../core/colors/app_colors.dart';

class TripHelpScreen extends StatelessWidget {
  const TripHelpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TripHelpController tripHelpController = Get.find();
    return Scaffold(
        appBar: CustomAppBar(
          title: "Cancel Reason",
          actions: [
            IconButton(
                onPressed: () => Get.find<HomeController>().launchWhatsApp(),
                icon: Image.asset(
                  AppIcons.customerSupport,
                  height: 30,
                  color: context.theme.iconTheme.color,
                ))
          ],
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GetX<TripHelpController>(
              builder: (controller) {
                return Column(
                  children: controller.tripCancelData
                      .map((e) => RideCancelReasonWidget(
                            item: e,
                          ))
                      .toList(),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.all(24.sp),
              child: GestureDetector(
                  onTap: () {
                    tripHelpController.cancelRide();
                  },
                  child: GreenButton(text: "Submit")),
            )
          ],
        ));
  }
}

class RideCancelReasonWidget extends StatelessWidget {
  final TripCancelData item;

  RideCancelReasonWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final TripHelpController tripHelpController = Get.find();
    return Obx(() {
      return ListTile(
        leading: Icon(
          tripHelpController.selectedValue.value == item.id ? Icons.check_circle : Icons.circle_outlined,
          color: tripHelpController.selectedValue.value == item.id ? AppColors.green33 : null,
        ),
        title: Text(item.reason ?? '',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            )),
        onTap: () {
          tripHelpController.selectedValue.value = item.id;
          tripHelpController.selectedId = item.id.toString();
        },
      );
    });
    // return Row(
    //   children: [
    //     Obx(() {
    //       return Radio<int?>(
    //         value: item.id,
    //         groupValue: tripHelpController.selectedValue.value,
    //         onChanged: (value) {
    //           tripHelpController.selectedValue.value = value;
    //           tripHelpController.selectedId = item.id.toString();
    //         },
    //       );
    //     }),
    //     Text(
    //       item.reason ?? "",
    //       style: TextStyle(
    //         fontWeight: FontWeight.w600,
    //         fontSize: 14.sp,
    //       ),
    //     ),
    //   ],
    // );
  }
}
