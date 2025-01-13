// import 'package:flutter/cupertino.dart';
// import 'package:get/get.dart';
// import 'package:waiver_client/vehicles/vehicles_model.dart';
//
// import '../../backend/model/booking/booking_model.dart';
// import '../api_services/api_services.dart';
// import '../profile/profile_model.dart';
//
// class VehiclesControllerBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => VehiclesController());
//   }
// }
//
// class VehiclesController extends GetxController {
//   static VehiclesController get to => Get.find();
//   RxList<VehicleData> vehicleData = <VehicleData>[].obs;
//   RxBool isLoading = false.obs;
//   RxBool isError = false.obs;
//   VehicleType? selectedVehicleType;
//   int? selectedVehicleId;
//   int? selectedTransmissionId;
//   List<VehicleType> vehicleTypes = [];
//   Transmission? selectedTransmissionType;
//   List<Transmission> transmissionTypes = [];
//   TextEditingController controllerVehicleBrand = TextEditingController();
//   TextEditingController controllerRegistrationNumber = TextEditingController();
//
//   @override
//   Future<void> onInit() async {
//     super.onInit();
//
//     try {
//       isLoading.value = true;
//       await Future.wait([
//         getVehicles(),
//         getVehicleTypes(),
//         getTransmissionTypes(), // Added missing parenthesis and comma
//       ]);
//       isError.value = false;
//     } catch (error) {
//       isError.value = true; // This should be true, not false
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Future<void> getVehicles() async {
//     try {
//       isLoading.value = true;
//       GetVehicles response = await ApiServices.getVehicles();
//       if (response.status == 200) {
//         vehicleData.value = response.data ?? [];
//       } else {
//         isError.value = true;
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Future<void> getVehicleTypes() async {
//     GetVehicleTypeResponseModel response = await ApiServices.getVehicleTypes();
//     vehicleTypes = response.data ?? [];
//   }
//
//   addVehicle() async {
//     try {
//       isLoading.value = true;
//       AddvehicleResponseModel response = await ApiServices.addVehicle(body: {
//         "name": controllerVehicleBrand.text,
//         "registration_number": controllerRegistrationNumber.text,
//         "vehicle_type": selectedVehicleId.toString(),
//         "transmission_type": selectedTransmissionId.toString()
//       });
//       if (response.status == 200) {
//         getVehicles();
//         Get.back();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   removeVehicle(String id) async {
//     try {
//       isLoading.value = true;
//       RemoveVehicleResponseModel response =
//           await ApiServices.removeVehicle(body: {"vehicle_id": id});
//     } finally {
//       isLoading.value = false;
//       getVehicles();
//     }
//   }
//
//   Future<void> getTransmissionTypes() async {
//     GetTransmissionTypeResponseModel response =
//         await ApiServices.getTransmissionTypes();
//     transmissionTypes = response.data ?? [];
//   }
// }
