import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class HomePageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomePageAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();
    return AppBar(
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      titleSpacing: 0,
      leading: const SizedBox.shrink(),
      leadingWidth: 0,
      automaticallyImplyLeading: false,
      title: Obx(() {
        return controller.choosingLcFromMap.value
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                          decoration: BoxDecoration(
                              color: context.theme.primaryColor,
                              borderRadius: BorderRadius.circular(12.sp),
                              boxShadow: [
                                BoxShadow(
                                    color: context.theme.shadowColor.withValues(alpha: 0.1),
                                    offset: const Offset(0, 2),
                                    blurRadius: 5)
                              ]),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () => Scaffold.of(context).openDrawer(),
                              icon: Icon(
                                Icons.notes_rounded,
                                size: 24.sp,
                                color: context.theme.tabBarTheme.indicatorColor,
                              ),
                            ),
                          )),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                              color: context.theme.primaryColor,
                              borderRadius: BorderRadius.circular(12.sp),
                              boxShadow: [
                                BoxShadow(
                                    color: context.theme.shadowColor.withValues(alpha: 0.1),
                                    offset: const Offset(0, 2),
                                    blurRadius: 5)
                              ]),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(10.sp, 10.sp, 10.sp, 0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Obx(() => SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Text(
                                              controller.pickUpLocation.value?.name.value ?? '',
                                              maxLines: 1,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.w500,
                                                color: context.theme.textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                          )),
                                    ),
                                  ],
                                ),
                              ),
                              controller.locDetailsLoading.value
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: LinearProgressIndicator(
                                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.grey122,
                                        ),
                                      ),
                                    )
                                  : SizedBox(height: 10.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
      }),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80.sp);
}
