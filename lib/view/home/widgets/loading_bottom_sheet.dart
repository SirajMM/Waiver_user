import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/loading_animation.dart';

class LoadingBottomSheet extends StatelessWidget {
  const LoadingBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.sp, horizontal: 20.sp),
      decoration: BoxDecoration(
          color: context.theme.primaryColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10.sp),
            topRight: Radius.circular(10.sp),
          )),
      child: ListView(
        shrinkWrap: true,
        children: [LoadingBarsAnimation(height: 300.sp)],
      ),
    );
  }
}
