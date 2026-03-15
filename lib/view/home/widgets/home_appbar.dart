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
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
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
                              Expanded(
                                child: Obx(() => Center(
                                      child: SingleChildScrollView(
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
                                      ),
                                    )),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                child: controller.locDetailsLoading.value
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: LinearProgressIndicator(
                                          minHeight: 3,
                                          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            AppColors.grey122,
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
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
