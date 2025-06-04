import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'app_buttons.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.showMenuButton,
    this.actions,
    required this.title,
    this.showBackButton = true,
    this.onBackTap,
  });
  final String title;
  final bool? showMenuButton;
  final bool showBackButton;
  final List<Widget>? actions;
  final Function()? onBackTap;
  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      backgroundColor: context.theme.primaryColor,
      surfaceTintColor: Colors.transparent,
      leading: (showMenuButton ?? false)
          ? Builder(
              builder: (context) => GestureDetector(
                    onTap: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                    child: Container(
                      padding: EdgeInsets.only(right: 15.sp, top: 15.sp),
                      child: Image.asset(
                        // AppIcons.menu,
                        "",
                        height: 25.sp,
                      ),
                    ),
                  ))
          : showBackButton
              ? Padding(
                  padding: EdgeInsets.all(10.sp),
                  child: BackArrow(
                    onTap: () {
                      Get.back();
                      onBackTap?.call();
                    },
                  ),
                )
              : SizedBox.shrink(),
      title: Text(
        title,
        style: TextStyle(fontSize: 20.sp),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
