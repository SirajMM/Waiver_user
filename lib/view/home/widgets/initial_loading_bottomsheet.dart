import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/route_trace_loader.dart';

/// Home loading sheet: a cab tracing a route from pickup to drop, plus a short message.
class LoadingBottomSheet extends StatelessWidget {
  final String? message;
  const LoadingBottomSheet({Key? key, this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(24.sp, 14.sp, 24.sp, 28.sp),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.white.withValues(alpha: 0.95),
                AppColors.grey249.withValues(alpha: 0.9),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40.sp,
                height: 4.sp,
                decoration: BoxDecoration(
                  color: AppColors.grey229,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: 18.sp),

              RouteTraceLoader(width: 260.sp, height: 110.sp),
              SizedBox(height: 18.sp),

              Shimmer.fromColors(
                baseColor: AppColors.black,
                highlightColor: AppColors.grey122,
                period: const Duration(milliseconds: 1800),
                child: Text(
                  message ?? "Getting things ready",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              SizedBox(height: 8.sp),
              Text(
                "Hang tight, this will only take a moment",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.grey93,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
