import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/controller/home/home_controller.dart';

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
          height: 30.sp,
          margin: EdgeInsets.only(top: 5.sp, bottom: 5.sp, left: 5.sp),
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
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: SvgPicture.asset(
              AppIcons.menu,
              color: context.theme.indicatorColor,
            ),
          )),
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Obx(() {
        return controller.choosingLcFromMap.value
            ? Container()
            : Container(
                margin:
                    EdgeInsets.symmetric(vertical: 25.sp, horizontal: 15.sp),
                padding: EdgeInsets.all(10.sp),
                decoration: BoxDecoration(
                    color: context.theme.primaryColor,
                    borderRadius: BorderRadius.circular(12.sp),
                    boxShadow: [
                      BoxShadow(
                          color:
                              context.theme.shadowColor.withValues(alpha: 0.5),
                          offset: const Offset(0, 0),
                          blurRadius: 1)
                    ]),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 250.sp,
                      child: controller.pickUpLocation == null
                          ? Text("Unknown Location",
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 18.sp, fontWeight: FontWeight.w500))
                          : Obx(() => Text(
                                controller.pickUpLocation?.name.value ?? '',
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w500),
                              )),
                    ),
                    SizedBox(
                      width: 30.sp,
                    )
                  ],
                ),
              );
      }),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(80.sp);
}
