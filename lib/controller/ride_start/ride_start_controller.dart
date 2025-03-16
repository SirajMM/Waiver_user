import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/ride_start/ride_start_model.dart';
import 'package:waiver_user/backend/parser/ride_start/ride_start_parser.dart';
import 'package:waiver_user/view/ride_start/ride_start_view.dart';

import '../../backend/model/trip_start/trip_start_model.dart';

class RideStartController extends GetxController implements GetxService {
  final RideStartParser parser;
  RideStartController({required this.parser});

  @override
  Future<void> onInit() async {
    super.onInit();
    try {
      rideId = Get.arguments;
      isLoading.value = true;

      sendLiveLocation();

      print(currentPosition.value?.latitude);
      print("currentPosition.value?.latitude");
      // getPolyPoints();
      updateTips();
      final result = await Future.wait([
        getRideDetails(),
        getRideOtp(),
        svgToBitmapDescriptor(AppIcons.mapMarker),
        svgToBitmapDescriptor(AppIcons.destinationMapMarker),
      ]);
      customIcon = result[2] as BitmapDescriptor;
      destinationIcon = result[3] as BitmapDescriptor;
      isError.value = false;
    } catch (error) {
      isError.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;
  Rx<LatLng?> currentLocation = Rx<LatLng?>(null);
  Rx<LatLng?> destination = Rx<LatLng?>(null);
  RxList<LatLng> polylineCoordinates = <LatLng>[].obs;
  Rx<RideData> rideData = RideData().obs;
  Rx<Position?> currentPosition = Rx<Position?>(null);
  RxList<Tip> tipMoney = <Tip>[].obs;
  Rx<RidePaymentData> paymentData = RidePaymentData().obs;
  RxString selected = "".obs;
  String? rideId;
  RxInt rideOtp = 0.obs;
  BitmapDescriptor? customIcon;
  BitmapDescriptor? destinationIcon;

  void updateTips() {
    tipMoney.value = [
      Tip(amount: "20"),
      Tip(amount: "50"),
      Tip(amount: "100"),
    ];
  }

  GoogleMapController? googleMapController;

  onMapCreate() async {
    googleMapController = await googleMapController;
    getCurrentPosition();
  }

  Future<void> getCurrentPosition() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      currentPosition.value = position;
      print(currentPosition.value);
      googleMapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(
          position.latitude,
          position.longitude,
        )),
      );
      print(currentPosition.value?.latitude);
      print("currentPosition.value?.latitude");
      getPolyPoints(); // Call getPolyPoints after currentPosition is set
    } catch (e) {
      print("Error getting current position: $e");
    }
  }

  void getPolyPoints() async {
    // PolylinePoints polylinePoints = PolylinePoints();
    // PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
    //     GoogleMapApiKeys.apiKey,
    //     PointLatLng(currentPosition.value?.latitude ?? 0.0,
    //         currentPosition.value?.longitude ?? 0.0),
    //     PointLatLng(destination.value?.latitude ?? 0.0,
    //         destination.value?.longitude ?? 0.0));
    // print(result.errorMessage);
    // print(result.status);
    // print(result.points);
    // if (result.points.isNotEmpty) {
    //   result.points.forEach((PointLatLng point) {
    //     LatLng latLng = LatLng(point.latitude, point.longitude);
    //     polylineCoordinates.add(latLng);
    //     print("Added point: $latLng"); // Print each added point
    //   });
    // }
  }

  Future<void> getRideDetails() async {
    RideDetailsResponseModel response = await ApiServices.getRideDetails(
        queryParameter: {"ride_id": rideId ?? ""});
    if (response.status == 200) {
      rideData.value = response.data ?? RideData();
      destination.value = LatLng(
          double.tryParse(response.data?.endLocationLat ?? "") ?? 0.0,
          double.tryParse(response.data?.endLocationLong ?? "") ?? 0.0);
    }
  }

  Future<void> getRideOtp() async {
    RideOtpModel otpResponse = await ApiServices.getRideOtp(
        queryParameter: {"ride_id": rideId ?? "", "type": "ADO"});
    if (otpResponse.status == 200) {
      rideOtp.value = otpResponse.data?.otp ?? 0;
    }
  }

  // Future<void> getRidePayment() async {
  //   try {
  //     isLoading.value = true;
  //     RidePaymentresponseModel response = await ApiServices.getRidePayment(
  //         queryParameter: {"ride_id": rideId ?? ""});
  //     if (response.status == 200) {
  //       paymentData.value = response.data ?? RidePaymentData();
  //       Get.bottomSheet(InvoiceBottomSheet(),
  //           isScrollControlled: true, isDismissible: false);
  //     }
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  void sendLiveLocation() {
    Geolocator.getPositionStream().listen((position) {
      currentPosition.value = position;
      currentLocation.value = LatLng(position.latitude, position.longitude);
    });
  }

  Future<BitmapDescriptor> svgToBitmapDescriptor(String assetName,
      {int size = 40}) async {
    String svgString = await rootBundle.loadString(assetName);

    final PictureInfo pictureInfo =
        await vg.loadPicture(SvgStringLoader(svgString), null);

    final double scaleFactor = .9;
    final int scaledSize = (size * scaleFactor).toInt();

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Scale up before rendering
    canvas.scale(scaleFactor, scaleFactor);
    canvas.drawPicture(pictureInfo.picture);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(scaledSize, scaledSize);

    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) throw Exception("Failed to convert SVG to ByteData");

    final Uint8List imageBytes = byteData.buffer.asUint8List();

    image.dispose();

    return BitmapDescriptor.bytes(imageBytes);
  }
}
