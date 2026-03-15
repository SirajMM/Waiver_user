import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';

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
          padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 20.sp),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.85),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: AppColors.white.withValues(alpha: (0.2))),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.white.withValues(alpha: 0.9),
                AppColors.grey249.withValues(alpha: 0.8),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Premium handle
              Container(
                width: 40.sp,
                height: 4.sp,
                decoration: BoxDecoration(
                  color: AppColors.grey229,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: 30.sp),

              // Animated Loading Icon
              Container(
                padding: EdgeInsets.all(16.sp),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blue.withValues(alpha: (0.1)),
                ),
                child: LoadingAnimationDots(
                  width: 60.sp,
                  height: 20.sp,
                ),
              ),
              SizedBox(height: 24.sp),

              // Title with Shimmer
              Shimmer.fromColors(
                baseColor: AppColors.black,
                highlightColor: AppColors.blue,
                child: Text(
                  message ?? "Fetching Data",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              SizedBox(height: 12.sp),

              // Subtitle
              Text(
                "Please wait while we process your request...",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.grey93,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 32.sp),

              // Decorative shimmers for "eye-catching" effect
              Row(
                children: [
                  Expanded(child: _buildDecorativeShimmer()),
                  SizedBox(width: 12.sp),
                  Expanded(child: _buildDecorativeShimmer()),
                ],
              ),
              SizedBox(height: 10.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecorativeShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.grey229.withValues(alpha: (0.5)),
      highlightColor: AppColors.white,
      child: Container(
        height: 8.sp,
        decoration: BoxDecoration(
          color: AppColors.grey229,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
