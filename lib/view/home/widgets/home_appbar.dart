import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class HomePageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomePageAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
        height: 30.sp,
        margin: EdgeInsets.only(top: 5.sp, bottom: 5.sp, left: 5.sp),
        decoration: BoxDecoration(
            color: Get.theme.primaryColor,
            borderRadius: BorderRadius.circular(5.sp),
            boxShadow: [
              BoxShadow(
                  color: AppColors.grey155.withOpacity(.80),
                  offset: const Offset(0, 0),
                  blurRadius: 15)
            ]),
        child: Builder(
          builder: (context) => GestureDetector(
            child: IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: SvgPicture.asset(
                AppIcons.menu,
                color: Get.theme.indicatorColor,
              ),
            ),
          ),
        ),
      ),
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Container(
        margin: EdgeInsets.symmetric(vertical: 25.sp, horizontal: 15.sp),
        padding: EdgeInsets.all(10.sp),
        decoration: BoxDecoration(
            color: Get.theme.primaryColor,
            borderRadius: BorderRadius.circular(12.sp),
            boxShadow: [
              BoxShadow(
                  color: AppColors.grey155.withOpacity(.80),
                  offset: const Offset(0, 0),
                  blurRadius: 15)
            ]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 250.sp,
              child: GetX<HomeController>(builder: (controller) {
                return Text(
                  controller.pickUpLocation?.name.value ?? "Unknown Location",
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
                );
              }),
            ),
            SizedBox(
              width: 30.sp,
            )
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80.sp);
}
