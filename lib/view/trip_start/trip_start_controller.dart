// import 'dart:ui' as ui;
//
// import 'package:flutter/services.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:waiver_client/constants/google_map_api_keys.dart';
// import 'package:waiver_client/trip_start/trip_start_model.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';
//
// import '../api_services/api_services.dart';
// import '../api_services/urls.dart';
// import '../assets/icons.dart';
// import '../constants/get_storage_constants.dart';
// import '../main.dart';
//
// class TripStartControllerBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut(() => TripStartController());
//   }
// }
//
// class TripStartController extends GetxController {
//   static TripStartController get to => Get.find();
//   String rideId = Get.arguments[4];
//   Rx<RideData> rideData = RideData().obs;
//   Location driverStartLocation = Location();
//   RxInt rideOtp = 0.obs;
//   BitmapDescriptor? customIcon;
//   BitmapDescriptor? driverIcon;
//
//   @override
//   Future<void> onInit() async {
//     super.onInit();
//     // await getRideDetails();
//     // customIcon = BitmapDescriptor.fromBytes(
//     // await getBytesFromAsset(AppIcons.mapMarker, 100));
//     // driverIcon = BitmapDescriptor.fromBytes(
//     //     await getBytesFromAsset(AppIcons.driverMapMarker, 100));
//
//     // destination = LatLng(
//     //     double.tryParse(rideData.value.startLocationLat ?? "0.0") ?? 0.0,
//     //     double.tryParse(rideData.value.startLocationLong ?? "0.0") ?? 0.0);
//
//     isLoading.value = true;
//     driverLocation.value = LatLng(
//         double.tryParse(driverStartLocation.currentLocLat ?? "0.0") ?? 0.0,
//         double.tryParse(driverStartLocation.currentLocLong ?? "0.0") ?? 0.0);
//     print(
//         "${WebSocketUrl.base}/ws/live-location/?token=${box.read(BoxKeys.token)}");
//     try {
//       print("websocket Start============");
//       // pickUpLocation = LatLng(11.00018, 75.9);
//       WebSocketChannel channel = WebSocketChannel.connect(Uri.parse(
//           "${WebSocketUrl.base}/ws/live-location/?token=${box.read(BoxKeys.token)}"));
//       await channel.ready;
//       channel.stream.listen((event) {
//         print("dsf");
//         var driverLocationModel = driverLocationModelFromJson(event);
//         driverLocation.value = LatLng(
//             double.parse(driverLocationModel.currentLocLat ?? "0"),
//             double.parse(driverLocationModel.currentLocLong ?? "0"));
//         print(driverLocation);
//         print(event);
//         print("websocket Working============");
//       });
//     } catch (error, s) {
//       print("websocket Error============");
//       print(s);
//     }
//
//     // double? endLocLat = double.tryParse(Get.arguments[2]) ?? 11;
//     // double? endLocLong = double.tryParse(Get.arguments[3]) ?? 75.5;
//
//     getPolyPoints();
//     isLoading.value = false;
//   }
//
//   GoogleMapController? googleMapController;
//
//   RxBool isLoading = false.obs;
//   WebSocketChannel? channel;
//
//   changeOnlineStatus() {}
//   Rx<LatLng?> driverLocation = Rx<LatLng?>(null);
//   LatLng? pickUpLocation;
//   LatLng? destination;
//   RxList<LatLng> polylineCoordinates = <LatLng>[].obs;
//
//   void getPolyPoints() async {
//     // try {
//     isLoading.value = true;
//     PolylinePoints polylinePoints = PolylinePoints();
//     //   PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
//     //       GoogleMapApiKeys.apiKey,
//     //       PointLatLng(driverLocation.value?.latitude ?? 0.0,
//     //           driverLocation.value?.longitude ?? 0.0),
//     //       PointLatLng(
//     //           destination?.latitude ?? 0.0, destination?.longitude ?? 0.0));
//     //   print(result.errorMessage);
//     //   print(result.status);
//     //   print(result.points);
//     //   if (result.points.isNotEmpty) {
//     //     result.points.forEach((PointLatLng point) {
//     //       LatLng latLng = LatLng(point.latitude, point.longitude);
//     //       polylineCoordinates.add(latLng);
//     //       print("Added point: $latLng"); // Print each added point
//     //     });
//     //   }
//     // } finally {
//     //   isLoading.value = false;
//     // }
//   }
//
//   getRideDetails() async {
//     try {
//       isLoading.value = true;
//       RideDetailsResponseModel response =
//           await ApiServices.getRideDetails(queryParameter: {"ride_id": rideId});
//       print(rideId);
//       if (response.status == 200) {
//         rideData.value = response.data ?? RideData();
//         driverStartLocation = response.data?.location ?? Location();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   startTrip() async {
//     // await getRideOtp(type: "APO");
//   }
//
//   Future<Uint8List> getBytesFromAsset(String path, int width) async {
//     ByteData data = await rootBundle.load(path);
//     ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
//         targetWidth: width);
//     ui.FrameInfo fi = await codec.getNextFrame();
//     return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
//         .buffer
//         .asUint8List();
//   }
// }
