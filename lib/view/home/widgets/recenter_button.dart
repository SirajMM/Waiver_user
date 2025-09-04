import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/view/home/widgets/tooltip_container.dart';

import '../../../controller/home/home_controller.dart';
import '../../../core/colors/app_colors.dart';

class Recenter extends StatelessWidget {
  const Recenter({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<HomeController>(
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            controller.recenterLoading.value ? TooltipContainer() : SizedBox.shrink(),
            GestureDetector(
              onTap: controller.recenter,
              child: Container(
                  padding: EdgeInsets.all(5.sp),
                  margin: EdgeInsets.all(10.sp),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.theme.primaryColor,
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.black.withValues(alpha: .1),
                          offset: Offset(3, 3),
                          blurRadius: 5,
                          spreadRadius: 5)
                    ],
                  ),
                  child: controller.recenterLoading.value
                      ? CupertinoActivityIndicator(radius: 12)
                      : Icon(Icons.location_searching)),
            )
          ],
        );
      },
    );
  }
}
