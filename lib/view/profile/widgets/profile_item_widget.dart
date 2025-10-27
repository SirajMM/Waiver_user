import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/circle_with_icon.dart';

class ProfileItemWidget extends StatelessWidget {
  final String title;
  final String data;
  final VoidCallback? onTap;
  final String icon;
  final bool isEditable;

  const ProfileItemWidget({
    super.key,
    required this.title,
    required this.data,
    this.onTap,
    required this.icon,
    this.isEditable = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEditable ? onTap : null,
      child: Container(
        margin: EdgeInsets.only(bottom: 20.sp, left: 15.sp, right: 15.sp),
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
        decoration: BoxDecoration(
          border: Border.all(color: context.theme.dividerColor, width: 1.5.sp),
          borderRadius: BorderRadius.circular(8.sp),
        ),
        child: Row(
          children: [
            CircleWithIcon(
              height: 43.sp,
              color: AppColors.grey249,
              child: Image.asset(
                icon,
                height: 25,
                width: 25,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey93,
                    ),
                  ),
                  SizedBox(height: 4.sp),
                  Text(
                    data,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.theme.textTheme.bodyMedium?.color,
                    ),
                    softWrap: true,
                  ),
                ],
              ),
            ),
            if (isEditable)
              Align(
                alignment: AlignmentGeometry.center,
                child: Padding(
                  padding: EdgeInsets.only(left: 8.sp, top: 10.sp),
                  child: SvgPicture.asset(
                    AppIcons.arrowRight,
                    color: context.theme.tabBarTheme.indicatorColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
