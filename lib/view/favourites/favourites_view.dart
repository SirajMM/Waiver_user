import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart'; // Use the correct GetX import
import 'package:waiver_user/assets/images.dart';
import 'package:waiver_user/backend/model/favourite/favourites_model.dart';
import 'package:waiver_user/controller/favourite/favourites_controller.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';
import 'package:waiver_user/core/widgets/app_bar.dart';
import 'package:waiver_user/core/widgets/app_buttons.dart';
import 'package:waiver_user/core/widgets/app_network_image.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/helper/router.dart';
import '../../core/constrains/get_storage_constants.dart';
import '../empty_page/empty_page.dart';
import '../error_page/error_page.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Favourites"),
      body: SafeArea(
        child: GetX<FavouritesController>(
          builder: (controller) {
            if (controller.isLoading.value) {
              return const LoadingBarsAnimation();
            } else if (controller.isError.value) {
              return const ErrorPage();
            } else if (controller.driverData.isEmpty) {
              return EmptyPage(
                text: "No Favorite Drivers found for this user",
              );
            } else {
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: controller.driverData
                          .map((element) => FavoriteDriverWidget(
                                item: element,
                              ))
                          .toList(),
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  GestureDetector(
                    onTap: () {
                      Get.toNamed(AppRoutes.getMyRides());
                    },
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 30.sp,
                            width: 30.sp,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.yellow230,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.add,
                                color: AppColors.black10,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 10.sp,
                          ),
                          Text(
                            "Add Favourite Drivers",
                            style: TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 16.sp),
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.sp),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}

class FavoriteDriverWidget extends StatelessWidget {
  final FavoriteDriverData item;

  const FavoriteDriverWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final FavouritesController controller = Get.find();

    return Container(
      padding: EdgeInsets.all(10.sp),
      margin: EdgeInsets.symmetric(vertical: 12.sp, horizontal: 22.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Driver Image
              AppNetworkImage(
                imageUrl: item.driverProfileImage ?? "",
                width: 45.sp,
                fit: BoxFit.fitWidth,
                radius: 20,
              ),

              SizedBox(width: 12.sp),

              // Driver Name & Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.driverName ?? "Not Available",
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      item.driverType == DriverTypes.chauffeur
                          ? 'Chauffeur'
                          : 'Driver',
                      style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey122,
                          fontWeight: FontWeight.w400),
                    ),
                    SizedBox(height: 4.sp),
                    Row(
                      children: [
                        Container(
                          height: 8.sp,
                          width: 8.sp,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (item.isOnline ?? false)
                                ? AppColors.green19
                                : AppColors.red,
                          ),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          (item.isOnline ?? false) ? "Online" : "Offline",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: (item.isOnline ?? false)
                                ? AppColors.green19
                                : AppColors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Rating
              Row(
                children: [
                  Icon(Icons.star_rate_rounded,
                      size: 20.sp, color: AppColors.yellow),
                  SizedBox(width: 4.sp),
                  Text(
                    (item.rating ?? 0.0).toString(),
                    style:
                        TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              SizedBox(width: 20.sp),

              GestureDetector(
                onTap: () => controller.removeFavorite(item),
                child: Container(
                  height: 30.sp,
                  width: 30.sp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellow230,
                  ),
                  child: Obx(() {
                    return Center(
                        child: item.isDeleteButtonLoading!.value
                            ? CupertinoActivityIndicator(color: AppColors.black)
                            : Icon(
                                Icons.delete_outline,
                                size: 18.sp,
                                color: AppColors.black10,
                              ));
                  }),
                ),
              ),
            ],
          ),
          if (item.isOnline ?? false) SizedBox(height: 20),
          if (item.isOnline ?? false)
            YellowButton(
              height: 35,
              text: 'Book Ride',
              fontSize: 16,
              onTap: () => controller.bookFromFav(item),
            ),
        ],
      ),
    );
  }
}
