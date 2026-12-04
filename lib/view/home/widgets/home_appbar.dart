import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/helper/router.dart';

/// Floating home top bar: menu, current pickup address, notifications.
class HomePageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomePageAppBar({super.key});

  // Design: 46pt tiles, 12pt radius, 10pt gaps, 15pt side inset.
  static double get _tileSize => 46.w;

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
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      titleSpacing: 0,
      leadingWidth: 0,
      toolbarHeight: preferredSize.height,
      automaticallyImplyLeading: false,
      title: Obx(() {
        return controller.choosingLcFromMap.value
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: SizedBox(
                  height: _tileSize,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SquareTile(
                        semanticLabel: 'Open menu',
                        icon: Icons.notes_rounded,
                        onTap: () => Scaffold.of(context).openDrawer(),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(child: _LocationTile(controller: controller)),
                      SizedBox(width: 10.w),
                      _SquareTile(
                        semanticLabel: 'Notifications',
                        icon: Icons.notifications_none_rounded,
                        onTap: () => Get.toNamed(AppRoutes.getNotification()),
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

BoxDecoration _tileDecoration(BuildContext context) => BoxDecoration(
      color: context.theme.primaryColor,
      borderRadius: BorderRadius.circular(12.r),
      boxShadow: [
        BoxShadow(
          color: context.theme.shadowColor.withValues(alpha: 0.10),
          offset: const Offset(0, 3),
          blurRadius: 10,
        )
      ],
    );

class _SquareTile extends StatelessWidget {
  const _SquareTile({required this.icon, required this.onTap, required this.semanticLabel});

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: HomePageAppBar._tileSize,
      decoration: _tileDecoration(context),
      child: IconButton(
        tooltip: semanticLabel,
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(icon, size: 24.sp, color: context.theme.tabBarTheme.indicatorColor),
      ),
    );
  }
}

/// Shows the resolved pickup address (no greeting here — that lives in the sheet).
class _LocationTile extends StatelessWidget {
  const _LocationTile({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: _tileDecoration(context),
      child: Obx(() => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Long addresses scroll sideways instead of being cut off.
              Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    controller.pickUpLocation.value?.name.value ?? '',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: context.theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: controller.locDetailsLoading.value
                    ? Padding(
                        padding: EdgeInsets.only(top: 5.h),
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.grey122),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          )),
    );
  }
}
