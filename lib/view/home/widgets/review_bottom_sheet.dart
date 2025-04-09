import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';

import '../../../core/colors/app_colors.dart';
import '../home_view.dart';

class ReviewBottomSheet extends StatefulWidget {
  @override
  _ReviewBottomSheetState createState() => _ReviewBottomSheetState();
}

class _ReviewBottomSheetState extends State<ReviewBottomSheet> {
  @override
  void initState() {
    super.initState();
    Get.find<HomeController>().reviewController = TextEditingController();
  }

  @override
  void dispose() {
    Get.find<HomeController>().reviewController.dispose();
    super.dispose();
  }

  // void _submitReview() {
  //   if (_reviewController.text.isNotEmpty && _rating > 0) {
  //     print('Review: ${_reviewController.text}, Rating: $_rating');
  //     Navigator.pop(context); // Close bottom sheet
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final HomeController homeController = Get.find<HomeController>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
            color: context.theme.primaryColor,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: .1),
                offset: Offset(3, 3),
                blurRadius: 5,
                spreadRadius: 5,
              )
            ],
            borderRadius: BorderRadius.vertical(top: Radius.circular(10.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                      onTap: () => {
                            homeController.passengerState.value =
                                PassengerState.idle,
                            homeController.recenter()
                          },
                      child: Icon(Icons.clear))),
              Text(
                "Post a Review",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),

              RatingBar.builder(
                initialRating: 0,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  homeController.postRating.value = rating;
                },
              ),

              SizedBox(height: 12),

              // Review TextField
              TextField(
                controller: homeController.reviewController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Write your review...",
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: context.theme.dividerColor,
                        width: 2), // Focused border color
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Colors.grey), // Default border color
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: AppColors
                            .yellow230), // Error border color when focused
                  ),
                ),
              ),

              SizedBox(height: 12),

              // Submit Button
              GetX<HomeController>(
                builder: (controller) {
                  return YellowButton(
                    text: "Submit Review",
                    isLoading: controller.reviewBtLoading.value,
                    onTap: controller.postReview,
                  );
                },
              ),

              SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
