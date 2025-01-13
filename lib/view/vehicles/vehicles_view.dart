// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:waiver_client/app_bar/app_bar.dart';
// import 'package:waiver_client/profile/profile_model.dart';
// import 'package:waiver_client/vehicles/vehicles_controller.dart';
//
// import '../app_buttons/app_buttons.dart';
// import '../app_colors/app_colors.dart';
// import '../assets/icons.dart';
// import '../error_page/error_page.dart';
// import '../loading_animation/loading_animation.dart';
// import '../text_fields/app_text_form_fields.dart';
//
// class VehiclesScreen extends StatelessWidget {
//   const VehiclesScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         bottomSheet: AddNewVehicle(),
//         appBar: appBar(title: "Vehicles"),
//         body: Container(
//           child: GetX<VehiclesController>(
//             builder: (controller) {
//               return controller.isLoading.value
//                   ? LoadingBarsAnimation()
//                   : controller.isError.value
//                       ? ErrorPage()
//                       : GetX<VehiclesController>(
//                           builder: (logic) {
//                             return Column(
//                               children: VehiclesController.to.vehicleData
//                                   .map((element) => VehicleWidget(
//                                         item: element,
//                                       ))
//                                   .toList(),
//                             );
//                           },
//                         );
//             },
//           ),
//         ));
//   }
// }
//
// class VehicleWidget extends StatelessWidget {
//   VehicleData item;
//
//   VehicleWidget({super.key, required this.item});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//         padding: EdgeInsets.all(16.sp),
//         margin: EdgeInsets.only(right: 24.sp, left: 14.sp, bottom: 16.sp),
//         decoration: BoxDecoration(
//           color: Get.theme.indicatorColor.withOpacity(.5),
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.name ?? "",
//                   style:
//                       TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
//                 ),
//                 Text(
//                   item.registrationNumber ??
//                       "" + " - " + item.vehicleType.toString(),
//                   style: TextStyle(
//                     fontSize: 12.sp,
//                   ),
//                 ),
//               ],
//             ),
//             GestureDetector(
//                 onTap: () {
//                   VehiclesController.to.removeVehicle(item.id ?? "");
//                 },
//                 child: Icon(Icons.cancel)),
//           ],
//         ));
//   }
// }
//
// class AddNewVehicle extends StatelessWidget {
//   const AddNewVehicle({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Get.bottomSheet(AddVehicleBottomSheet());
//       },
//       child: Container(
//         height: 57.sp,
//         width: 300.sp,
//         decoration: BoxDecoration(
//             color: Get.theme.primaryColor,
//             border: Border.all(color: AppColors.grey229),
//             borderRadius: BorderRadius.circular(10)),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             Container(
//               height: 30.sp,
//               width: 30.sp,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: AppColors.yellow230,
//               ),
//               child: Center(
//                 child: Icon(
//                   Icons.add,
//                 ),
//               ),
//             ),
//             Text(
//               "Add New Vehicle",
//               style: TextStyle(fontSize: 16.sp),
//             ),
//             SizedBox(),
//             SizedBox(),
//             SizedBox(),
//             Container(
//                 padding: EdgeInsets.only(right: 8.sp),
//                 child: SvgPicture.asset(AppIcons.arrowRight)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class AddVehicleBottomSheet extends StatelessWidget {
//   const AddVehicleBottomSheet({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: Get.width,
//       padding: EdgeInsets.all(24.sp),
//       decoration: BoxDecoration(
//           color: Get.theme.primaryColor,
//           borderRadius: BorderRadius.circular(10)),
//       child: SingleChildScrollView(
//         child: Column(
//           children: [
//             Text("Add Vehicle Details",
//                 style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20.sp)),
//             SizedBox(
//               height: 16.sp,
//             ),
//             AppTextFormField(
//               controller: VehiclesController.to.controllerVehicleBrand,
//               header: "",
//               placeHolder: "Vehicle Brand",
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             AppTextFormField(
//               controller: VehiclesController.to.controllerRegistrationNumber,
//               header: "",
//               placeHolder: "Vehicle Registration Number",
//             ),
//             SizedBox(
//               height: 16.sp,
//             ),
//             AppDropDownFormField(
//                 placeHolder: "Vehicle Type",
//                 onChange: (vehicleType) {
//                   VehiclesController.to.selectedVehicleType = vehicleType;
//                   VehiclesController.to.selectedVehicleId = vehicleType?.id;
//                 },
//                 value: VehiclesController.to.selectedVehicleType,
//                 itemList: VehiclesController.to.vehicleTypes,
//                 label: (vehicleType) => vehicleType.name),
//             SizedBox(
//               height: 16.sp,
//             ),
//             AppDropDownFormField(
//                 placeHolder: "Vehicle Transmission Type",
//                 onChange: (vehicleTransmissionType) {
//                   VehiclesController.to.selectedTransmissionType =
//                       vehicleTransmissionType;
//                   VehiclesController.to.selectedTransmissionId =
//                       vehicleTransmissionType?.id;
//                 },
//                 value: VehiclesController.to.selectedTransmissionType,
//                 itemList: VehiclesController.to.transmissionTypes,
//                 label: (transmissionType) => transmissionType.name),
//             SizedBox(
//               height: 27.sp,
//             ),
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(
//                   size: 30.sp,
//                   color: AppColors.grey93,
//                   Icons.info_outline,
//                 ),
//                 SizedBox(
//                   width: 10.sp,
//                 ),
//                 Text(
//                   'Why adding vehichle?" Waiver reminds of\n document expiry',
//                   style: TextStyle(color: AppColors.grey93),
//                 ),
//               ],
//             ),
//             SizedBox(
//               height: 24.sp,
//             ),
//             GestureDetector(
//                 onTap: () {
//                   VehiclesController.to.addVehicle();
//                 },
//                 child: GreenButton(text: "Register"))
//           ],
//         ),
//       ),
//     );
//   }
// }
