import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/text_fields/app_text_form_fields.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/view/home/home_view.dart';

import '../../../controller/home/home_controller.dart';

class SearchDestination extends StatelessWidget {
  const SearchDestination({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        Recenter(),
        Container(
          padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 20.sp),
          decoration: BoxDecoration(
              color: context.theme.primaryColor,
              boxShadow: [
                BoxShadow(
                    color: AppColors.black.withOpacity(.1),
                    offset: Offset(3, 3),
                    blurRadius: 5,
                    spreadRadius: 5)
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.sp),
                topRight: Radius.circular(20.sp),
              )),
          child: ListView(
            shrinkWrap: true,
            children: [
              AppTextFormField(
                  readOnly: true,
                  onTap: () {
                    final HomeController hController =
                        Get.find<HomeController>();
                    Get.toNamed(AppRoutes.getSelectLocations(),
                        arguments: {'fromFav': false});
                    hController.isFromFav.value = false;
                    hController.driverType.value = "";
                    hController.driverId.value = "";
                  },
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.sp),
                      borderSide: BorderSide(color: AppColors.grey93)),
                  placeHolder: "Search Destination",
                  prefixIcon: Container(
                    padding: EdgeInsets.symmetric(horizontal: 15.sp),
                    child: SvgPicture.asset(
                      AppIcons.searchIcon,
                      color: AppColors.grey93,
                    ),
                  ),
                  controller: TextEditingController(),
                  header: ""),
              SizedBox(
                height: 10.sp,
              ),
              // Text(
              //   "Explore",
              //   style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp),
              // ),
              // SizedBox(
              //   height: 10.sp,
              // ),
              // Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: homeController.tripTypes
              //         .map((trip) =>
              //         SolidButton(
              //           height: 50.sp,
              //           width: 155.sp,
              //           prefixIcon: Image.asset(
              //             trip.image,
              //             width: 50.sp,
              //           ),
              //           text: trip.text,
              //           onTap: () {
              //             homeController.selectedTripTypes.value = trip;
              //             Get.toNamed(AppRoutes.selectLocations);
              //           },
              //         ))
              //         .toList())
            ],
          ),
        ),
      ],
    );
  }
}
