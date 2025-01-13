// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart'; // Use the correct GetX import
// import 'package:waiver_client/app_routes/app_routes.dart';
// import 'package:waiver_client/favourites/favourites_controller.dart';
// import 'package:waiver_client/favourites/favourites_model.dart';
//
// import '../app_bar/app_bar.dart';
// import '../app_colors/app_colors.dart';
// import '../assets/images.dart';
// import '../empty_page/empty_page.dart';
// import '../error_page/error_page.dart';
// import '../loading_animation/loading_animation.dart';
//
// class FavouritesScreen extends StatelessWidget {
//   const FavouritesScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: appBar(title: "Favourites"),
//       body: GetX<FavouritesController>(
//         builder: (controller) {
//           if (controller.isLoading.value) {
//             return const LoadingBarsAnimation();
//           } else if (controller.isError.value) {
//             return const ErrorPage();
//           } else if (controller.driverData.isEmpty) {
//             return EmptyPage(
//               text: "No Favorite Drivers found for this user",
//             );
//           } else {
//             return ListView(
//               children: [
//                 Column(
//                   children: FavouritesController.to.driverData
//                       .map((element) => FavoriteDriverWidget(
//                             item: element,
//                           ))
//                       .toList(),
//                 ),
//                 SizedBox(
//                   height: 20.sp,
//                 ),
//                 GestureDetector(
//                   onTap: () {
//                     Get.toNamed(AppRoutes.myRides);
//                   },
//                   child: Center(
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           height: 30.sp,
//                           width: 30.sp,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: AppColors.yellow230,
//                           ),
//                           child: Center(
//                             child: Icon(
//                               Icons.add,
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           width: 4.sp,
//                         ),
//                         Text(
//                           "Add Favourite Drivers",
//                           style: TextStyle(
//                               fontWeight: FontWeight.w500, fontSize: 16.sp),
//                         )
//                       ],
//                     ),
//                   ),
//                 )
//               ],
//             );
//           }
//         },
//       ),
//     );
//   }
// }
//
// class FavoriteDriverWidget extends StatelessWidget {
//   FavoriteDriverData item;
//
//   FavoriteDriverWidget({super.key, required this.item});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//         padding: EdgeInsets.all(16.sp),
//         margin: EdgeInsets.all(24.sp),
//         decoration: BoxDecoration(
//           color: AppColors.grey187,
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Image.asset(AppImages.driver),
//             SizedBox(
//               width: 12.sp,
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.driverName ?? "Guy Hawkins",
//                   style:
//                       TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
//                 ),
//                 Row(
//                   children: [
//                     Container(
//                       height: 8.sp,
//                       width: 8.sp,
//                       decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: item.isOnline ?? false
//                               ? AppColors.green19
//                               : AppColors.red),
//                     ),
//                     SizedBox(
//                       width: 4.sp,
//                     ),
//                     Text(
//                       item.isOnline ?? false ? "Online" : "Offline",
//                       style: TextStyle(
//                           fontSize: 12.sp,
//                           color: item.isOnline ?? false
//                               ? AppColors.green19
//                               : AppColors.red),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             SizedBox(
//               width: 12.sp,
//             ),
//             Icon(
//               size: 20.sp,
//               Icons.star_rate_rounded,
//               color: AppColors.yellow,
//             ),
//             Text(
//               (item.rating ?? 0.0).toString(),
//               style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
//             ),
//             SizedBox(
//               width: 55.sp,
//             ),
//             GestureDetector(
//               onTap: () {
//                 print(item.id);
//                 FavouritesController.to.removeFavorite(item.id ?? "");
//               },
//               child: Container(
//                 height: 30.sp,
//                 width: 30.sp,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: AppColors.yellow230,
//                 ),
//                 child: Center(
//                   child: Icon(
//                     Icons.check,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ));
//   }
// }
