// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart'; // Use the correct GetX import
// import 'package:waiver_client/app_bar/app_bar.dart';
// import 'package:waiver_client/app_colors/app_colors.dart';
// import 'package:waiver_client/subscription/subscription_controller.dart';
// import 'package:waiver_client/subscription/subscription_model.dart';
//
// import '../assets/images.dart';
// import '../empty_page/empty_page.dart';
// import '../error_page/error_page.dart';
// import '../loading_animation/loading_animation.dart';
//
// class SubscriptionScreen extends StatelessWidget {
//   const SubscriptionScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: appBar(title: "Selection"),
//       body: GetX<SubscriptionController>(
//         builder: (controller) {
//           if (controller.isLoading.value) {
//             return const LoadingBarsAnimation();
//           } else if (controller.isError.value) {
//             return const ErrorPage();
//           } else if (controller.subData.isEmpty) {
//             return EmptyPage(
//               text: "No Favorite Drivers found for this user",
//             );
//           } else {
//             return ListView(
//               children: [
//                 SizedBox(
//                   height: 24.sp,
//                 ),
//                 Column(
//                   children: SubscriptionController.to.subData
//                       .map((element) => SubscriptionWidget(
//                             item: element,
//                           ))
//                       .toList(),
//                 ),
//               ],
//             );
//           }
//         },
//       ),
//     );
//   }
// }
//
// class SubscriptionWidget extends StatelessWidget {
//   final SubscriptionTypeData item;
//
//   SubscriptionWidget({super.key, required this.item});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: Get.width,
//       margin: EdgeInsets.symmetric(horizontal: 24.sp),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: AppColors.grey229),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: Get.width,
//             height: 52.sp,
//             decoration: BoxDecoration(
//               color: AppColors.grey249,
//               border: Border(
//                 bottom: BorderSide(color: AppColors.grey229),
//               ),
//             ),
//             child: Padding(
//               padding: EdgeInsets.all(16.sp),
//               child: Text(
//                 item.name ?? "",
//                 style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
//               ),
//             ),
//           ),
//           Image.asset(AppImages.subImage),
//         ],
//       ),
//     );
//   }
// }
