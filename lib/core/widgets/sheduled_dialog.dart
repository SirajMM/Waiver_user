import 'package:flutter/material.dart';
import 'dart:math';

import 'package:get/get.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

import '../../assets/images.dart';

class RideScheduledDialog extends StatelessWidget {
  const RideScheduledDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  AppImages.schedulePopupImage,
                  color: AppColors.yellow230,
                ),
                Icon(
                  Icons.check_circle_rounded,
                  size: 48,
                  color: AppColors.black,
                )
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Your ride scheduled\nsuccessfully',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check your notifications',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.yellow230,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: Get.back,
                child: const Text(
                  'Ok',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFFF00);
    final center = Offset(size.width / 2, size.height / 2);
    final radii = [3.0, 4.0, 2.5, 2.0, 1.8];

    final angles = [0.0, pi / 3, pi / 2, pi, 4 * pi / 3];
    final distances = [40, 35, 45, 38, 32];

    for (int i = 0; i < angles.length; i++) {
      final dx = center.dx + distances[i] * cos(angles[i]);
      final dy = center.dy + distances[i] * sin(angles[i]);
      canvas.drawCircle(Offset(dx, dy), radii[i % radii.length], paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
