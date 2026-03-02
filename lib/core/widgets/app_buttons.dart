import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

class GreenButton extends StatelessWidget {
  final String text;
  final double? height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  final Widget? icon;
  const GreenButton({
    super.key,
    required this.text,
    this.height,
    this.fontSize,
    this.onTap,
    this.width,
    this.radius,
    this.isLoading,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: GestureDetector(
        onTap: (isLoading ?? false) ? null : onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
            width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular((isLoading ?? false) ? 55.sp : radius ?? 8.sp),
              color: AppColors.yellow230,
            ),
            child: Center(
              child: isLoading ?? false
                  ? CircularProgressIndicator(
                      color: AppColors.white,
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        icon != null
                            ? Container(
                                padding: EdgeInsets.only(right: 10.sp),
                                child: icon,
                              )
                            : const SizedBox(),
                        Text(
                          text,
                          style: TextStyle(
                              fontSize: fontSize ?? 16.sp,
                              color: AppColors.black,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class WhiteButton extends StatelessWidget {
  final String text;
  final double? height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  final Widget? icon;

  const WhiteButton({
    super.key,
    required this.text,
    this.height,
    this.icon,
    this.fontSize,
    this.onTap,
    this.width,
    this.radius,
    this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: GestureDetector(
        onTap: (isLoading ?? false) ? null : onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.all(5.sp),
            height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
            width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey155, width: 1.5.sp),
              borderRadius: BorderRadius.circular((isLoading ?? false) ? 55.sp : radius ?? 8.sp),
              color: AppColors.white,
            ),
            child: Center(
              child: isLoading ?? false
                  ? CircularProgressIndicator(
                      color: AppColors.white,
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        icon != null
                            ? Container(
                                padding: EdgeInsets.only(right: 10.sp),
                                child: icon,
                              )
                            : const SizedBox(),
                        Text(
                          text,
                          style: TextStyle(fontSize: fontSize ?? 16.sp, color: AppColors.black),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// class BlackButton extends StatelessWidget {
//   final String text;
//   final double? height;
//   final double? width;
//   final double? fontSize;
//   final double? radius;
//   final void Function()? onTap;
//   final bool? isLoading;
//   final Widget? icon;
//
//   const BlackButton({
//     super.key,
//     required this.text,
//     this.height,
//     this.icon,
//     this.fontSize,
//     this.onTap,
//     this.width,
//     this.radius,
//     this.isLoading,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: height,
//       width: width,
//       child: GestureDetector(
//         onTap: (isLoading ?? false) ? null : onTap,
//         child: Center(
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 250),
//             padding: EdgeInsets.all(5.sp),
//             height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
//             width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
//             decoration: BoxDecoration(
//               border: Border.all(color: AppColors.grey155, width: 1.5.sp),
//               borderRadius: BorderRadius.circular(
//                   (isLoading ?? false) ? 55.sp : radius ?? 8.sp),
//               color: AppColors.white,
//             ),
//             child: Center(
//               child: isLoading ?? false
//                   ? CircularProgressIndicator(
//                       color: AppColors.white,
//                     )
//                   : Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         icon != null
//                             ? Container(
//                                 padding: EdgeInsets.only(right: 10.sp),
//                                 child: icon,
//                               )
//                             : const SizedBox(),
//                         Text(
//                           text,
//                           style: TextStyle(
//                               fontSize: fontSize ?? 16.sp,
//                               color: AppColors.black),
//                         ),
//                       ],
//                     ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class BackArrow extends StatelessWidget {
  final void Function()? onTap;
  const BackArrow({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
            decoration: BoxDecoration(
                border: Border.all(color: context.theme.dividerColor, width: 1.5.sp),
                shape: BoxShape.circle),
            padding: EdgeInsets.all(5.sp),
            child: SvgPicture.asset(
              AppIcons.arrowLeft,
              color: context.theme.tabBarTheme.indicatorColor,
            )));
  }
}

class RedButton extends StatelessWidget {
  final String text;
  final double? height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  final Widget? icon;
  const RedButton({
    super.key,
    required this.text,
    this.height,
    this.fontSize,
    this.onTap,
    this.width,
    this.radius,
    this.isLoading,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: GestureDetector(
        onTap: (isLoading ?? false) ? null : onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
            width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular((isLoading ?? false) ? 55.sp : radius ?? 8.sp),
              color: AppColors.red,
            ),
            child: Center(
              child: isLoading ?? false
                  ? CircularProgressIndicator(
                      color: AppColors.white,
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        icon != null
                            ? Container(
                                padding: EdgeInsets.only(right: 10.sp),
                                child: icon,
                              )
                            : const SizedBox(),
                        Text(
                          text,
                          style: TextStyle(fontSize: fontSize ?? 16.sp, color: AppColors.white),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class YellowButton extends StatelessWidget {
  final String text;
  final double? height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  final Color? backgroundColor;
  final Color? forGroundColor;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  const YellowButton({
    super.key,
    required this.text,
    this.height,
    this.fontSize,
    this.onTap,
    this.width,
    this.radius,
    this.isLoading,
    this.prefixIcon,
    this.suffixIcon,
    this.backgroundColor,
    this.forGroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: GestureDetector(
        onTap: (isLoading ?? false) ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
          width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              (isLoading ?? false) ? 55.sp : radius ?? 8.sp,
            ),
            color: backgroundColor ?? AppColors.yellow230,
          ),
          child: Center(
            child: isLoading ?? false
                ? CircularProgressIndicator(
                    color: forGroundColor ?? AppColors.black,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (prefixIcon != null)
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: prefixIcon!,
                        ),
                      Flexible(
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: fontSize ?? 16.sp,
                            color: forGroundColor ?? AppColors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (suffixIcon != null)
                        Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: suffixIcon!,
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class SolidButton extends StatelessWidget {
  final String text;
  final double? height, width, fontSize, radius;
  final Color? buttonColor, borderColor, foregroundColor;
  final TextStyle? style;
  final VoidCallback? onTap;
  final bool isLoading;
  final Widget? prefixIcon, suffixIcon;

  const SolidButton({
    super.key,
    required this.text,
    this.height,
    this.width,
    this.fontSize,
    this.radius,
    this.buttonColor,
    this.foregroundColor,
    this.borderColor,
    this.style,
    this.onTap,
    this.isLoading = false,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final defaultHeight = height ?? 52.sp;
    final defaultWidth = width ?? 370.sp;
    final defaultRadius = radius ?? 8.sp;

    return SizedBox(
      height: defaultHeight,
      width: defaultWidth,
      child: ClipRect(
        child: GestureDetector(
          onTap: isLoading ? null : onTap,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: isLoading ? 60.sp : defaultHeight,
              width: isLoading ? 60.sp : defaultWidth,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor ?? Colors.transparent),
                borderRadius: BorderRadius.circular(isLoading ? 55.sp : defaultRadius),
                color: buttonColor ?? AppColors.yellow230,
              ),
              child: Center(
                child: isLoading
                    ? CircularProgressIndicator(color: AppColors.black)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (prefixIcon != null) SizedBox(width: 5.w),
                          if (prefixIcon != null) prefixIcon!,
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              text,
                              style: style ??
                                  TextStyle(
                                      fontSize: fontSize ?? 16.sp,
                                      color: foregroundColor ?? AppColors.black),
                            ),
                          ),
                          if (suffixIcon != null) suffixIcon!,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BlackButton extends StatelessWidget {
  final String text;
  final double? height;
  final double? width;
  final double? fontSize;
  final double? radius;
  final void Function()? onTap;
  final bool? isLoading;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  const BlackButton({
    super.key,
    required this.text,
    this.height,
    this.fontSize,
    this.onTap,
    this.width,
    this.radius,
    this.isLoading,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: GestureDetector(
        onTap: (isLoading ?? false) ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: (isLoading ?? false) ? height ?? 60.sp : height ?? 52.sp,
          width: (isLoading ?? false) ? height ?? 60.sp : width ?? 370.sp,
          decoration: BoxDecoration(
            // border: Border.all(color: AppColors.grey155),
            borderRadius: BorderRadius.circular(
              (isLoading ?? false) ? 55.sp : radius ?? 8.sp,
            ),
            color: AppColors.black,
          ),
          child: Center(
            child: isLoading ?? false
                ? CircularProgressIndicator(
                    color: AppColors.black,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      prefixIcon ??
                          SizedBox(
                            width: 0.sp,
                          ),
                      Text(
                        text,
                        style: TextStyle(fontSize: fontSize ?? 16.sp, color: AppColors.white),
                      ),
                      suffixIcon ??
                          SizedBox(
                            width: 0.sp,
                          ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
