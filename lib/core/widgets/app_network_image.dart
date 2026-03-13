import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final double? radius;
  final bool? isProfile;
  final BoxFit? fit;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.radius,
    this.fit,
    this.isProfile,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFullUrl = imageUrl.contains(AppUrls.baseUrlForImage);
    final String fullImageUrl = isFullUrl ? imageUrl : "${AppUrls.baseUrlForImage}/$imageUrl";

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? 0),
      child: Image.network(
        fullImageUrl,
        height: height,
        width: width ?? 50.sp,
        fit: fit ?? BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          log("image url :$fullImageUrl");
          return isProfile ?? false
              ? Container(
                  padding: EdgeInsets.all(7.sp),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.white),
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    "assets/icons/user.svg",
                    color: AppColors.white,
                    height: (height ?? 50.sp) - 14,
                    width: (width ?? 50.sp) - 14,
                  ),
                )
              : SizedBox(
                  height: height,
                  width: width ?? 50.sp,
                  child: Icon(Icons.broken_image_rounded, color: AppColors.black),
                );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return SizedBox(
            height: height ?? 50.sp,
            width: width ?? 50.sp,
            child: Center(
              child: CircularProgressIndicator.adaptive(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(AppColors.white),
              ),
            ),
          );
        },
      ),
    );
  }
}
