import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/view/home/widgets/tooltip_container.dart';

import '../../../controller/home/home_controller.dart';
import '../../../core/colors/app_colors.dart';

/// Floating 46pt circular "my location" button shown above home sheets.
class Recenter extends StatelessWidget {
  const Recenter({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<HomeController>(
      builder: (controller) {
        return Padding(
          padding: EdgeInsets.only(right: 15.w, bottom: 16.h, top: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              controller.recenterLoading.value ? TooltipContainer() : const SizedBox.shrink(),
              Semantics(
                button: true,
                label: 'Go to my location',
                child: GestureDetector(
                  onTap: controller.recenter,
                  child: Container(
                    width: 46.w,
                    height: 46.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.theme.primaryColor,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withValues(alpha: .12),
                          offset: const Offset(0, 3),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: controller.recenterLoading.value
                        ? const CupertinoActivityIndicator(radius: 10)
                        : Icon(
                            Icons.my_location_rounded,
                            size: 22.sp,
                            color: context.theme.tabBarTheme.indicatorColor,
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
