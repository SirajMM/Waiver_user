import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

import '../../assets/images.dart';

class ConfirmPaymentWithDriverDialog extends StatelessWidget {
  const ConfirmPaymentWithDriverDialog({super.key});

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
                  Icons.payment,
                  size: 48,
                  color: AppColors.black,
                )
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Please Confirm Your payment with the driver.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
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
