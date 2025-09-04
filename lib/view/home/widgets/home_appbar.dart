import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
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
      leadingWidth: 45.sp,
      leading: Container(
          margin: EdgeInsets.only(top: 8.sp, bottom: 8.sp, left: 5.sp),
          decoration: BoxDecoration(
              color: context.theme.primaryColor,
              borderRadius: BorderRadius.circular(5.sp),
              boxShadow: [
                BoxShadow(
                    color: context.theme.shadowColor.withValues(alpha: 0.5),
                    offset: const Offset(0, 0),
                    blurRadius: 1)
              ]),
          child: IconButton(
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: SvgPicture.asset(
              AppIcons.menu,
              color: context.theme.tabBarTheme.indicatorColor,
            ),
          )),
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Obx(() {
        return controller.choosingLcFromMap.value
            ? Container()
            : Container(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.symmetric(vertical: 25.sp, horizontal: 15.sp),
                decoration: BoxDecoration(
                    color: context.theme.primaryColor,
                    borderRadius: BorderRadius.circular(12.sp),
                    boxShadow: [
                      BoxShadow(
                          color: context.theme.shadowColor.withValues(alpha: 0.5),
                          offset: const Offset(0, 0),
                          blurRadius: 1)
                    ]),
                child: Column(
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
                        : SizedBox(height: 10),
                  ],
                ),
              );
      }),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80.sp);
}
