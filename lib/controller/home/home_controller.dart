import 'dart:async';
import 'dart:developer';
import 'dart:ui' as ui;
import 'dart:math' show cos, sqrt, asin, sin, pi;

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:smart_app_update_flutter/smart_app_update_flutter.dart' as sm;
import 'package:url_launcher/url_launcher.dart';
import 'package:waiver_user/assets/icons.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/api/endpoints/urls.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
import 'package:waiver_user/core/constrains/app_constants.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/helper/router.dart';
import 'package:waiver_user/main.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:location/location.dart' as loc;

import '../../backend/model/home/home_model.dart';
import '../../backend/model/ride_option/ride_options_model.dart';
import '../../backend/model/ride_start/ride_start_model.dart';
import '../../backend/model/trip_start/trip_start_model.dart';
import '../../core/constrains/ride_status_constants.dart';
import '../../core/constrains/google_map_api_keys.dart';
import '../../core/constrains/service_area.dart';
import '../../core/widgets/confirm_payment_with_driver_dialog.dart';
import '../../core/widgets/payment_method_changed_dialog.dart';
import '../../core/widgets/ride_cancelled_dialog.dart';

import '../../core/widgets/payment_dialog.dart';
import 'home_offers_controller.dart';

class HomeController extends GetxController
    with GetTickerProviderStateMixin, WidgetsBindingObserver
    implements GetxService {
  final HomeParser parser;
  HomeController({required this.parser});

  loc.LocationData? currentLocation;
  late Razorpay razorpay;
  RxInt remainingTime = 60.obs;
  late DateTime endTime;
  Timer? timer;
  RxDouble postRating = 0.0.obs;
  RxDouble mapBottomPadding = 0.0.obs;
  RxBool choosingLcFromMap = false.obs;
  RxBool isPickupLoc = false.obs;
  RxBool locDetailsLoading = false.obs;
  RxBool showRetryButton = false.obs;
  RxList<LatLng> polyLines = <LatLng>[].obs;
  late TextEditingController reviewController;
  Rx<TripsLocations?> pickUpLocation = Rx<TripsLocations?>(null);
  Rx<DropLocations?> destinationLocation = Rx<DropLocations?>(null);
  WebSocketChannel? socketChannel;
  StreamSubscription? _socketSubscription;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 3;
  DateTime _lastUpdate = DateTime.now();

  RxBool isRideSheetMinimized = false.obs;

  void toggleRideSheet() {
    isRideSheetMinimized.toggle();
  }

  @override
  void onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    reviewController = TextEditingController();
    try {
      currentLocation = AppConstants.locationData;
      pickUpLocation.value = TripsLocations(
        latitude: currentLocation?.latitude ?? 9.9816,
        longitude: currentLocation?.longitude ?? 76.2999,
        name: '',
      );

      await _loadMapMarkers();

      recenter();
    } catch (error, s) {
      isError.value = false;
      AppConstants.handleError(error, s: s);
    }
  }

  Future<void> _loadMapMarkers() async {
    if (customIcon != null) return;

    List<Future> apis = [
      svgToBitmapDescriptor(AppIcons.mapMarker, size: 30),
      svgToBitmapDescriptor(AppIcons.destinationMapMarker, size: 35),
      svgToBitmapDescriptor(AppIcons.mapLocationPicker),
      svgToBitmapDescriptor(AppIcons.driverMarker, size: 35),
    ];

    final results = await Future.wait(apis);

    customIcon = results[0] as BitmapDescriptor;
    destinationPositionIcon = results[1] as BitmapDescriptor;
    chooseLocIcon = results[2] as BitmapDescriptor;
    vehicleIcon = results[3] as BitmapDescriptor;
  }

  @override
  void onReady() async {
    super.onReady();
    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handlePaymentExternalWallet);
    currentLocationOnChange();
    latestActiveRide();
    getDriverPosition();
    checkForUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (Get.currentRoute == AppRoutes.getHome()) latestActiveRide();
      if (socketChannel == null) {
        _reconnectAttempts = 0;
        getDriverPosition();
      }
    }
  }

  @override
  void onClose() {
    _driverAnim?.dispose();
    _pickupAnim?.dispose();
    _reconnectTimer?.cancel();
    _socketSubscription?.cancel();
    socketChannel?.sink.close();
    razorpay.clear();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  RxString paymentType = "".obs;
  Rx<PaymentMethodData?> selectedPaymentMethod = Rx<PaymentMethodData?>(null);
  List<PaymentMethodData> paymentOption = [
    PaymentMethodData(
      name: "Pay Driver",
      image: "currency_rupee",
      subtext: "Pay Driver via UPI or Cash",
    ),
    PaymentMethodData(name: "Online", image: "credit_card", subtext: "UPI,Visa or MasterCard"),
  ];
  RxDouble cameraZoom = 15.0.obs;
  RxBool recenterLoading = false.obs;
  RxBool reviewBtLoading = false.obs;

  RxBool isFromFav = false.obs;
  RxString driverId = ''.obs;
  RxString driverType = ''.obs;

  void checkOut() {
    if (razorpayOrderId == null || (razorpayOrderId?.isEmpty ?? true)) {
      return AppConstants.showToast(message: 'Razorpay order id is not generated.Try with cash payment');
    }
    final double toPay = double.tryParse(this.total ?? '0') ?? 0;
    Map<String, dynamic> options = {
      'key': 'rzp_live_RAQZCEedNkxXEj',
      'order_id': razorpayOrderId,
      'amount': (toPay * 100).toString(),
      'name': 'Waiver',
      'prefill': {'contact': '123245', 'email': 'jho@gmail.com'},
      'external': {
        'wallets': ['paytm'],
      },
    };
    try {
      razorpay.open(options);
    } catch (e, stackTrace) {
      debugPrint('Error: $e');
      debugPrint('Stack Trace: $stackTrace');
    }
  }

  bool isRecalculatingRoute = false;
  int consecutiveDeviations = 0;

  void getDriverPosition() {
    if (isClosed) return;

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _socketSubscription?.cancel();
    _socketSubscription = null;
    socketChannel?.sink.close();
    socketChannel = null;

    try {
      Uri url = Uri.parse(
        "${WebSocketUrl.base}${WebSocketUrl.liveLocation}token=${box.read(BoxKeys.token)}",
      );
      final channel = WebSocketChannel.connect(url);
      socketChannel = channel;

      _socketSubscription = channel.stream.listen(
        (value) {
          _reconnectAttempts = 0;

          GetDriverPostionResponseModel response = getDriverPostionResponseModelFromJson(value);
          final newLatLng = LatLng(response.currentLocLat ?? 0, response.currentLocLong ?? 0);
          animateMarker(animatedDriverPosition, newLatLng, isDriver: true);
          driverPostion.value = newLatLng;

          if (animatedDriverPosition.value?.latitude != null &&
              passengerState.value == PassengerState.waitingForDriver &&
              pickUpLocation.value?.latitude.value != null) {
            polyline.value = Polyline(
              polylineId: PolylineId("waiting driver"),
              color: Get.isDarkMode ? Colors.white70 : Colors.black,
              width: 4,
              points: [
                animatedDriverPosition.value!,
                LatLng(pickUpLocation.value!.latitude.value, pickUpLocation.value!.longitude.value),
              ],
            );
          }
        },
        onError: (error, s) {
          log(error.toString(), error: error, stackTrace: s);
          _scheduleReconnect();
        },
        onDone: () {
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e, s) {
      log(e.toString(), error: e, stackTrace: s);
      // AppConstants.handleError('Error in getting driver location.', s: s);
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (isClosed) return;

    _socketSubscription?.cancel();
    _socketSubscription = null;
    socketChannel?.sink.close();
    socketChannel = null;

    if (_reconnectAttempts >= _maxReconnectAttempts) {
      log('WebSocket reconnect: max attempts ($_maxReconnectAttempts) reached — giving up.');
      return;
    }

    _reconnectAttempts++;
    final delaySeconds = 1 << _reconnectAttempts;
    log(
      'WebSocket reconnect: attempt $_reconnectAttempts of $_maxReconnectAttempts in ${delaySeconds}s',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!isClosed) getDriverPosition();
    });
  }

  Future<void> checkoutCashPayment() async {
    try {
      passengerState.value = PassengerState.loading;
      PaymentSuccessModel response = await ApiServices.cashPayment(
        body: {"ride_id": box.read(BoxKeys.rideId)},
      );
      if (response.status == 200) {
        Get.dialog(ConfirmPaymentWithDriverDialog());
      }
    } catch (e) {
      AppConstants.handleError(e);
    } finally {
      polyline.value = null;
      passengerState.value = PassengerState.idle;
    }
  }

  Future<void> changePaymentMethod() async {
    try {
      passengerState.value = PassengerState.loading;
      PaymentChangeModel paymentSetResponse = await ApiServices.changePaymentType(
        body: {"ride_id": rideID.value, "payment_type": paymentType.value},
      );
      if (paymentSetResponse.status == 200) {
        Get.back();
        paymentType.value = paymentSetResponse.data?.paymentType ?? "";
        print(paymentType.value);
        if (paymentType.value == 'ONL') await getRidePayment(rideID.value);
        print(paymentSetResponse.data?.paymentType);
        Get.dialog(PaymentMethodChangedDialog());
      }
    } catch (e, s) {
      log(e.toString(), error: e, stackTrace: s);
      AppConstants.showToast(message: 'Oops Something went wrong');
    } finally {
      passengerState.value = PassengerState.makingPayment;
    }
  }

  Future<void> handlePaymentSuccess(PaymentSuccessResponse response) async {
    print(response.data);
    razorpayPaymentId = response.paymentId ?? "";
    razorpaySignature = response.signature ?? "";
    Get.dialog(PaymentDialog(isSuccess: true, message: response.paymentId ?? '')).then((value) async {
      await paymentSuccessful();
    });
  }

  void handlePaymentError(PaymentFailureResponse response) {
    getRidePayment(rideID.value);
    print(response.message);
    Get.dialog(PaymentDialog(isSuccess: false, message: response.message ?? ''));
  }

  void handlePaymentExternalWallet(ExternalWalletResponse response) {
    print(response);
    Get.dialog(PaymentDialog(isSuccess: true, message: response.walletName ?? ''));
  }

  Future<void> paymentSuccessful() async {
    try {
      passengerState.value = PassengerState.loading;

      PaymentSuccessModel response = await ApiServices.paymentSuccess(
        body: {
          "razorpay_order_id": razorpayOrderId,
          "razorpay_payment_id": razorpayPaymentId,
          "razorpay_signature": razorpaySignature,
        },
      );
      if (response.status == 200) {
        Get.defaultDialog(middleText: "Ride has Been completed");
        passengerState.value = PassengerState.idle;
        Get.until((route) => route.settings.name == AppRoutes.getHome());
      } else {
        getRidePayment(rideID.value);
        Get.defaultDialog(middleText: "Payment Api Error ${response.message}");
      }
    } catch (e) {
      AppConstants.handleError(e);
    } finally {
      polyline.value = null;
      passengerState.value = PassengerState.idle;
    }
  }

  BitmapDescriptor? customIcon;
  BitmapDescriptor? chooseLocIcon;

  BitmapDescriptor? destinationPositionIcon;
  BitmapDescriptor? vehicleIcon;

  Rx<Polyline?> polyline = Rx<Polyline?>(null);

  RxBool isLoading = false.obs;
  RxBool isError = false.obs;

  final Completer<GoogleMapController> googleMapController = Completer<GoogleMapController>();
  Future<void> onMapCreate(GoogleMapController mapController) async {
    try {
      if (!googleMapController.isCompleted) googleMapController.complete(mapController);

      loadMapStyle();
      final GoogleMapController controller = await googleMapController.future;

      await controller.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(
            pickUpLocation.value?.latitude.value ?? 0.0,
            pickUpLocation.value?.longitude.value ?? 0.0,
          ),
        ),
      );
    } catch (error) {
      isError.value = false;
    }
  }

  Future<void> onCameraIdle() async {
    if (passengerState.value == PassengerState.idle) {
      final String? locName = await getLocationDetails();
      if (choosingLcFromMap.value && !isPickupLoc.value) {
        destinationLocation.value?.name.value = locName ?? '';
        destinationLocation.refresh();
      } else {
        pickUpLocation.value?.name.value = locName ?? '';
        pickUpLocation.refresh();
      }
      log('pickup location name ${pickUpLocation.value?.name.value}');
      log('drop off location name ${destinationLocation.value?.name.value}');
    }
  }

  void onCameraMove(CameraPosition position) {
    cameraZoom.value = position.zoom;

    if (passengerState.value == PassengerState.idle) {
      if (choosingLcFromMap.value && !isPickupLoc.value) {
        if (destinationLocation.value == null) {
          destinationLocation.value = DropLocations(name: '', latitude: 0.0, longitude: 0.0);
        }
        destinationLocation.value?.longitude.value = position.target.longitude;
        destinationLocation.value?.latitude.value = position.target.latitude;
        destinationLocation.refresh();
      } else {
        pickUpLocation.value?.longitude.value = position.target.longitude;
        pickUpLocation.value?.latitude.value = position.target.latitude;
        pickUpLocation.refresh();
      }
    }
  }

  Future<String?> getLocationDetails() async {
    try {
      locDetailsLoading.value = true;
      if (passengerState.value == PassengerState.idle) {
        final double? lat;
        final double? log;
        if (choosingLcFromMap.value && !isPickupLoc.value) {
          lat = destinationLocation.value?.latitude.value;
          log = destinationLocation.value?.longitude.value;
        } else {
          lat = pickUpLocation.value?.latitude.value;
          log = pickUpLocation.value?.longitude.value;
        }

        GoogleLocationResponse response = await ApiServices.getCurrentLocation(lat ?? 0.0, log ?? 0.0);

        // Reuse this reverse geocode to cache the pickup's state (no extra API call).
        if (!(choosingLcFromMap.value && !isPickupLoc.value)) {
          setPickupState(_stateFrom(response.results), lat ?? 0.0, log ?? 0.0);
        }

        // String? neighborhood = response.results?.firstOrNull?.addressComponents
        //     ?.firstWhereOrNull((address) => ((address.types ?? []).contains("neighborhood")))
        //     ?.longName;
        //
        // String? political = response.results?.firstOrNull?.addressComponents
        //     ?.firstWhereOrNull((address) => ((address.types ?? []).contains("political")))
        //     ?.longName;
        // String? sublocality = response.results?.firstOrNull?.addressComponents
        //     ?.firstWhereOrNull((address) => ((address.types ?? []).contains("sublocality")))
        //     ?.longName;
        // String? locality = response.results?.firstOrNull?.addressComponents
        //     ?.firstWhereOrNull((address) => ((address.types ?? []).contains("locality")))
        //     ?.longName;
        //
        // String? premise = response.results?.firstOrNull?.addressComponents
        //     ?.firstWhereOrNull((address) => ((address.types ?? []).contains("premise")))
        //     ?.longName;

        if (response.results?.isNotEmpty ?? false) {
          final address = response.results![0].formattedAddress ?? '';
          final regex = RegExp(
            r'[!@#\$%\^&\*\(\)_\+\=\[\]{};:\'
            "\\|<>\/?\+\-]",
          );
          final hasSpecialChars = regex.hasMatch(address);

          String returnAddress = address;

          if (hasSpecialChars) {
            final parts = address.split(',');
            final firstWords = parts.first.trim().split(' ');
            final lastWord = firstWords.length > 1 ? "${firstWords.last}," : '';
            returnAddress = lastWord + parts.skip(1).join(',').trim();
          }

          return returnAddress;
        }

        // return ({premise, neighborhood, political, sublocality, locality}
        //     .toList()
        //     .where((name) => name != null)
        //     .join(","));
      } else {
        return "";
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      locDetailsLoading.value = false;
    }
    return null;
  }

  /// State of the pickup point, cached together with the coordinates it was resolved for,
  /// so a stale or out-of-order result is never applied to a different pickup point.
  String? _pickupState;
  LatLng? _pickupStateFor;

  void setPickupState(String? state, double lat, double lng) {
    _pickupState = state;
    _pickupStateFor = LatLng(lat, lng);
  }

  static String? _stateFrom(List<Result>? results) {
    for (final result in results ?? const <Result>[]) {
      for (final c in result.addressComponents ?? const <AddressComponent>[]) {
        if (c.types?.contains('administrative_area_level_1') ?? false) {
          return c.longName;
        }
      }
    }
    return null;
  }

  /// Returns true if the current pickup is inside [ServiceArea]; otherwise shows a toast
  /// and returns false. Covers every pickup source (search, map pin, GPS default). Uses the
  /// cached state when it matches the current coordinates, otherwise reverse geocodes once.
  Future<bool> ensurePickupInServiceArea() async {
    final pickup = pickUpLocation.value;
    if (pickup == null) {
      AppConstants.showToast(message: 'Please select Pickup location');
      return false;
    }
    final lat = pickup.latitude.value;
    final lng = pickup.longitude.value;
    if (_pickupStateFor != LatLng(lat, lng)) {
      try {
        final response = await ApiServices.getCurrentLocation(lat, lng);
        setPickupState(_stateFrom(response.results), lat, lng);
      } catch (e, s) {
        AppConstants.handleError(e, s: s);
        return false;
      }
    }
    if (ServiceArea.isStateAllowed(_pickupState)) return true;
    AppConstants.showToast(message: 'Pickup is available only in ${ServiceArea.allowedStatesLabel}');
    return false;
  }

  Future<void> makePhoneCall() async {
    final Uri uri = Uri.parse('tel:$driverMobile');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $driverMobile';
    }
  }

  Rx<RideOptionsData?> selectedRideOption = Rx<RideOptionsData?>(null);
  RxList<RideOptionsData> rideOptions = <RideOptionsData>[].obs;

  RxBool isRideOptionsLoading = false.obs;

  Rx<TripType?> selectedTripTypes = Rx<TripType?>(null);
  List<TripType> tripTypes = <TripType>[
    TripType(text: "Driver", image: AppIcons.chauffeurIcon, typeCode: DriverTypes.chauffeur),
    TripType(text: "Cab", image: AppIcons.cabIcon, typeCode: DriverTypes.driver),
  ];

  Rx<PassengerState> passengerState = PassengerState.idle.obs;

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }

  int otp = 000000;

  Future<void> getOtp({required String type, required String rideId}) async {
    try {
      RideOtpModel response = await ApiServices.getRideOtp(
        queryParameter: {"ride_id": rideId, "type": type},
      );
      if (response.status == 200) {
        otp = response.data?.otp ?? 0;
      }
    } catch (e) {
      AppConstants.showToast(message: 'Oops Something went wrong');
    }
  }

  RxString driverName = ''.obs;
  RxString tripType = ''.obs;
  RxString duration = ''.obs;
  RxString distance = ''.obs;
  RxString rating = '0'.obs;
  RxString rideType = ''.obs;
  RxString driverMobile = ''.obs;
  RxString endLocation = ''.obs;
  RxString passenger = ''.obs;
  RxString profileImage = ''.obs;
  RxString startLocation = ''.obs;
  RxString amount = ''.obs;
  RxString discountAmount = ''.obs;
  RxString totalPayable = ''.obs;
  RxString rideID = ''.obs;
  RxString vehicle = ''.obs;

  Rx<LatLng?> driverPostion = Rx<LatLng?>(null);
  Rx<LatLng?> animatedPickupPosition = Rx<LatLng?>(null);
  Rx<LatLng?> animatedDriverPosition = Rx<LatLng?>(null);

  AnimationController? _driverAnim;
  AnimationController? _pickupAnim;
  Rx<RideDetailsResponseModel?> rideDetails = Rx<RideDetailsResponseModel?>(null);

  /// The ride whose details last loaded and its drop point (`lat`/`long` are
  /// null when the API gave none). The ride sheet loads its banners from it.
  final Rxn<({String rideId, double? lat, double? long})> rideDrop =
      Rxn<({String rideId, double? lat, double? long})>();

  Future<void> getRideDetails({required String rideId}) async {
    try {
      RideDetailsResponseModel response = await ApiServices.getRideDetails(
        queryParameter: {"ride_id": rideId},
      );
      if (response.status == 200) {
        driverName.value = response.data?.driverName ?? "";
        rating.value = response.data?.rating ?? '0';
        driverMobile.value = response.data?.phone ?? "";
        if (response.data?.location?.driverType == "CHR") {
          tripType.value = "Driver";
        } else {
          tripType.value = "Cab";
        }
        rideID.value = response.data?.id ?? "";
        amount.value = response.data?.fare ?? "N/A";
        discountAmount.value = response.data?.referralDiscount ?? "0";
        totalPayable.value = response.data?.total ?? "N/A";
        passenger.value = response.data?.passenger ?? "";
        profileImage.value = response.data?.profileImage ?? "";
        vehicle.value = response.data?.vehicle ?? "";
        distance.value = response.data?.distance ?? "NA";
        duration.value = AppConstants.formatSecondsToHrAndMin(response.data?.duration ?? 0);

        box.write(BoxKeys.rideId, response.data?.id);
        box.write(BoxKeys.driverId, response.data?.driver);

        selectedTripTypes.value = response.data?.rideType == DriverTypes.chauffeur
            ? TripType(text: "Driver", image: AppIcons.chauffeurIcon, typeCode: DriverTypes.chauffeur)
            : TripType(text: "Cab", image: AppIcons.cabIcon, typeCode: DriverTypes.driver);
        startLocation.value = response.data?.startLocation ?? '';
        endLocation.value = response.data?.endLocation ?? '';
        // Set last: the ride sheet fetches the section B banners for the
        // drop point as soon as this changes.
        rideDrop.value = (
          rideId: rideID.value,
          lat: double.tryParse(response.data?.endLocationLat ?? ''),
          long: double.tryParse(response.data?.endLocationLong ?? ''),
        );
      }
    } catch (e, s) {
      passengerState.value = PassengerState.idle;
      AppConstants.handleError(e, s: s);
    }
  }

  String? total;
  String? promo;
  String? tax;
  String? fare;
  String? razorpayOrderId;
  String? razorpayPaymentId;
  String? razorpaySignature;

  Future<void> getRidePayment(String rideId) async {
    try {
      RidePaymentresponseModel response = await ApiServices.getRidePayment(
        queryParameter: {"ride_id": rideId},
      );
      if (response.status == 200) {
        total = response.data?.total;
        promo = response.data?.promo;
        tax = response.data?.tax;
        fare = response.data?.fare;
        discountAmount.value = response.data?.referralDiscount ?? "0";
        razorpayOrderId = response.data?.razorpayOrderId;
        paymentType.value = response.data?.paymentType ?? "";
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
      log(e.toString(), error: e, stackTrace: s);
    }
  }

  Future<void> latestActiveRide({bool diableLoader = false}) async {
    try {
      if (!diableLoader) isLoading.value = true;
      RideDetailsResponseModel response = await ApiServices.latestActiveRide();
      if (!diableLoader) isLoading.value = false;

      final rideData = response.data;
      final rideId = rideData?.id ?? "";
      final rideStatus = rideData?.rideStatus ?? "";

      log('status $rideStatus');

      if (rideData == null || rideStatus.isEmpty) {
        polyline.value = null;
        passengerState.value = PassengerState.idle;
        return;
      }

      switch (rideStatus) {
        case RideStatusConstants.accepted:
          Get.until((route) => route.settings.name == AppRoutes.home);
          passengerState.value = PassengerState.loading;
          await getRideDetails(rideId: rideId);
          passengerState.value = PassengerState.waitingForDriver;
          break;

        case RideStatusConstants.ridePlaced:
          passengerState.value = PassengerState.loading;
          await getRideDetails(rideId: rideId);
          await getOtp(type: "APO", rideId: rideId);
          passengerState.value = PassengerState.driverArrived;
          break;

        case RideStatusConstants.onGoing:
          passengerState.value = PassengerState.loading;
          final lat = double.tryParse(rideData.endLocationLat ?? "");
          final long = double.tryParse(rideData.endLocationLong ?? "");
          if (lat != null && long != null) {
            destinationLocation.value = DropLocations(
              name: rideData.endLocation ?? "",
              latitude: lat,
              longitude: long,
            );
          }

          await getRideDetails(rideId: rideId);
          await calculateRoute();
          passengerState.value = PassengerState.goingToDestination;
          break;

        case RideStatusConstants.rideFinished:
          passengerState.value = PassengerState.loading;
          polyline.value = null;
          await getRideDetails(rideId: rideId);
          await getOtp(type: "ADO", rideId: rideId);
          passengerState.value = PassengerState.reachedDestination;
          break;

        case RideStatusConstants.paymentInitiated:
          passengerState.value = PassengerState.loading;
          polyline.value = null;
          await getRideDetails(rideId: rideId);
          await getRidePayment(rideId);
          log("await getRidePayment($rideId)");
          passengerState.value = PassengerState.makingPayment;
          break;

        case RideStatusConstants.cancelled:
          passengerState.value = PassengerState.idle;
          polyline.value = null;
          await getRideDetails(rideId: rideId);
          Get.dialog(RideCancelledDialog(isCancelledUser: false));

          break;

        case RideStatusConstants.completed:
          passengerState.value = PassengerState.idle;
          polyline.value = null;
          await getRideDetails(rideId: rideId);
          break;

        default:
          passengerState.value = PassengerState.idle;
          break;
      }
    } catch (error, stackTrace) {
      passengerState.value = PassengerState.idle;
      AppConstants.handleError(error, s: stackTrace);
    } finally {
      if (isLoading.value) isLoading.value = false;
    }
  }

  Future<void> loadMapStyle() async {
    final isDarkMode = box.read(BoxKeys.darkMode) == "1";
    final controller = await googleMapController.future;

    final stylePath =
        isDarkMode ? 'assets/map_theme/dark_theme.json' : 'assets/map_theme/light_theme.json';

    final style = await rootBundle.loadString(stylePath);
    await controller.setMapStyle(style);
  }

  Future<BitmapDescriptor> svgToBitmapDescriptor(String assetName, {double size = 40}) {
    return BitmapDescriptor.asset(ImageConfiguration(size: Size(size, size)), assetName);
  }

  // Future<BitmapDescriptor> svgToBitmapDescriptor(String assetName, {int size = 40}) async {
  //   String svgString = await rootBundle.loadString(assetName);
  //
  //   final PictureInfo pictureInfo = await vg.loadPicture(SvgStringLoader(svgString), null);
  //
  //   final double scaleFactor = .9;
  //   final int scaledSize = (size * scaleFactor).toInt();
  //
  //   final ui.PictureRecorder recorder = ui.PictureRecorder();
  //   final Canvas canvas = Canvas(recorder);
  //
  //   // Scale up before rendering
  //   canvas.scale(scaleFactor, scaleFactor);
  //   canvas.drawPicture(pictureInfo.picture);
  //
  //   final ui.Picture picture = recorder.endRecording();
  //   final ui.Image image = await picture.toImage(scaledSize, scaledSize);
  //   // final ui.Image image = await pictureInfo.picture.toImage(size, size);
  //
  //   final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  //   if (byteData == null) throw Exception("Failed to convert SVG to ByteData");
  //
  //   final Uint8List imageBytes = byteData.buffer.asUint8List();
  //
  //   pictureInfo.picture.dispose();
  //   image.dispose();
  //
  //   return BitmapDescriptor.bytes(imageBytes, height: 40.0, width: 40.0);
  // }

  /// Moves the map to the user's current GPS position.
  ///
  /// - Normal mode: also resets the pickup to the current position and resolves its address.
  /// - Choose-from-map mode: only moves the camera. [onCameraMove]/[onCameraIdle] then update
  ///   whichever point is being picked (pickup or destination), so the other one is untouched.
  Future<void> recenter() async {
    if (recenterLoading.value) return;
    recenterLoading.value = true;

    final pickingOnMap = choosingLcFromMap.value;
    final previousPickupName = pickUpLocation.value?.name.value ?? '';
    try {
      if (!pickingOnMap) {
        pickUpLocation.value?.name.value = "Loading...";
        if (passengerState.value != PassengerState.idle) {
          latestActiveRide(diableLoader: true);
        }
      }
      cameraZoom.value = 15.0;

      final newLoc = await loc.Location().getLocation();
      recenterLoading.value = false;
      saveLocationData(newLoc);
      final target = LatLng(newLoc.latitude ?? 0.0, newLoc.longitude ?? 0.0);

      if (!pickingOnMap) {
        pickUpLocation.value = TripsLocations(
          name: "Loading...",
          latitude: target.latitude,
          longitude: target.longitude,
        );
      }

      final controller = await googleMapController.future;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(zoom: cameraZoom.value, target: target)),
      );

      if (!pickingOnMap) {
        pickUpLocation.value?.name.value = await getLocationDetails() ?? '';
      }
    } catch (e, s) {
      // e.g. location permission denied or GPS off: don't leave "Loading..." behind.
      if (!pickingOnMap) pickUpLocation.value?.name.value = previousPickupName;
      AppConstants.handleError(e, s: s);
    } finally {
      recenterLoading.value = false;
    }
  }

  Future<void> postReview() async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      if (reviewController.text.isEmpty && postRating != 0) {
        AppConstants.showToast(message: 'Select a rating and write your review');
        return;
      }
      reviewBtLoading.value = true;
      String? driverId = box.read(BoxKeys.driverId) ?? "";
      final res = await ApiServices.postReview(
        body: {
          "driver": driverId,
          "ride": rideID.value,
          "review": reviewController.text,
          "rating": postRating.value,
        },
      );
      if (res.statusCode == 200) {
        AppConstants.showToast(message: 'Review Posted Successfully.', isSuccess: true);
        passengerState.value = PassengerState.idle;
        Get.until((route) => route.settings.name == AppRoutes.getHome());
        postRating.value = 0.0;
      } else {
        AppConstants.showToast(message: 'Failed to post review');
        passengerState.value = PassengerState.idle;
        Get.until((route) => route.settings.name == AppRoutes.getHome());
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    } finally {
      reviewBtLoading.value = false;
      recenter();
    }
  }

  void currentLocationOnChange() {
    loc.Location().onLocationChanged.listen((newLoc) async {
      // Reduced throttle to allow smoother animation if updates are frequent
      if (DateTime.now().difference(_lastUpdate).inMilliseconds < 500) return;
      _lastUpdate = DateTime.now();

      if (passengerState.value == PassengerState.goingToDestination) {
        saveLocationData(newLoc);
        currentLocation = newLoc;
        final currentLatLng = LatLng(newLoc.latitude ?? 0.0, newLoc.longitude ?? 0.0);

        animateMarker(animatedPickupPosition, currentLatLng, isDriver: false);

        trimPolyline(currentLatLng);

        pickUpLocation.value?.longitude.value = newLoc.longitude ?? 0.0;
        pickUpLocation.value?.latitude.value = newLoc.latitude ?? 0.0;
        final controller = await googleMapController.future;
        controller.animateCamera(CameraUpdate.newLatLng(currentLatLng));

        if (hasDeviated(currentLatLng, polyLines, thresholdMeters: 50)) {
          consecutiveDeviations++;
          if (consecutiveDeviations > 2 && !isRecalculatingRoute) {
            log("User deviated from route → Recalculating...");
            await calculateRoute();
            consecutiveDeviations = 0;
          }
        } else {
          consecutiveDeviations = 0;
        }
      }
    });
  }

  void animateMarker(Rx<LatLng?> position, LatLng newLatLng, {bool isDriver = false}) {
    if (isClosed) return;

    final oldLatLng = position.value ?? newLatLng;

    if (isDriver) {
      _driverAnim?.stop();
      _driverAnim?.dispose();
      _driverAnim = null;
    } else {
      _pickupAnim?.stop();
      _pickupAnim?.dispose();
      _pickupAnim = null;
    }

    final controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

    if (isDriver) {
      _driverAnim = controller;
    } else {
      _pickupAnim = controller;
    }

    final latTween = Tween<double>(begin: oldLatLng.latitude, end: newLatLng.latitude);
    final lngTween = Tween<double>(begin: oldLatLng.longitude, end: newLatLng.longitude);

    Animation<double> animation = CurvedAnimation(parent: controller, curve: Curves.linear);

    animation.addListener(() {
      position.value = LatLng(latTween.evaluate(animation), lngTween.evaluate(animation));
    });

    controller.forward().then((value) {
      if (isDriver) {
        if (_driverAnim == controller) _driverAnim = null;
      } else {
        if (_pickupAnim == controller) _pickupAnim = null;
      }
      controller.dispose();
    });
  }

  Future<void> acceptOrRejectScheduledRide(id, rideStatus) async {
    try {
      final res = await ApiServices.changeScheduledRideStatus(id: id, rideStatus: rideStatus);
      if (res.statusCode == 200) {
        AppConstants.showToast(message: 'Success.', isSuccess: true);
      } else {
        AppConstants.showToast(message: 'Failed');
      }
    } catch (e, s) {
      AppConstants.handleError(e, s: s);
    }
  }

  Future<void> launchWhatsApp({String message = ''}) async {
    final Uri whatsapp = Uri.parse('https://wa.me/918599099085');
    await launchUrl(whatsapp);
  }

  void saveLocationData(loc.LocationData locationData) {
    currentLocation = locationData;
    // Shared fix for the rest of the app (banner requests read it). Before this
    // it was only set from storage at startup, so it stayed null all session
    // on a first launch.
    AppConstants.locationData = locationData;
    box.write(BoxKeys.lastLocation, {
      'latitude': locationData.latitude,
      'longitude': locationData.longitude,
      'accuracy': locationData.accuracy,
      'altitude': locationData.altitude,
      'speed': locationData.speed,
      'speedAccuracy': locationData.speedAccuracy,
      'heading': locationData.heading,
      'time': locationData.time,
    });
    if (Get.isRegistered<HomeOffersController>()) {
      Get.find<HomeOffersController>().onLocationAvailable();
    }
  }

  void startTimer() {
    remainingTime.value = 60;
    endTime = DateTime.now().add(Duration(seconds: remainingTime.value));
    cancelTimer();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final diff = endTime.difference(DateTime.now()).inSeconds;
      remainingTime.value = diff > 0 ? diff : 0;

      if (remainingTime.value == 0) {
        cancelTimer();
        showRetryButton.value = true;
        // Get.back();
      } else {
        if (showRetryButton.value) showRetryButton.value = false;
      }
    });
  }

  void cancelTimer() {
    timer?.cancel();
  }

  Future<void> checkForUpdate() async {
    // if (Platform.isAndroid && kReleaseMode)
    //   await InAppUpdate.checkForUpdate().then((info) async {
    //     if (info.updateAvailability == UpdateAvailability.updateAvailable) {
    //       await InAppUpdate.startFlexibleUpdate();
    //       InAppUpdate.completeFlexibleUpdate().then((_) {}).catchError((e, s) {
    //         log(e.toString(), error: e, stackTrace: s);
    //       });
    //     }
    //   }).catchError((e, s) {
    //     log(e.toString(), error: e, stackTrace: s);
    //   });

    // await AppVersionUpdate.checkForUpdates(
    //         appleId: 'com.waiver.client', playStoreId: 'com.waiver.client')
    //     .then((data) async {
    //   if (data.canUpdate!) {
    //     //showDialog(... your custom widgets view)
    //     //or use our widgets
    //     // AppVersionUpdate.showAlertUpdate
    //     // AppVersionUpdate.showBottomSheetUpdate
    //     // AppVersionUpdate.showPageUpdate
    //
    //     AppVersionUpdate.showAlertUpdate(
    //       mandatory: isForceUpdate,
    //       appVersionResult: data,
    //       context: Get.context!,
    //     );
    //   }
    // });

    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        // Zero interval only while developing; Firebase throttles release apps that fetch on
        // every launch. One hour keeps a newly set force_update reasonably quick to arrive.
        RemoteConfigSettings(
          minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 1),
          fetchTimeout: const Duration(seconds: 10),
        ),
      );
      await remoteConfig.fetchAndActivate();
      final isForceUpdate = remoteConfig.getBool("force_update");
      await sm.AppUpdateManager.checkAndPrompt(
        forceUpdate: isForceUpdate,
        repeat_totalminutes: isForceUpdate ? 0 : 60,
      );
    } catch (e, s) {
      // Offline / fetch failure: skip the update check this launch instead of erroring.
      log('Update check skipped', error: e, stackTrace: s);
    }
  }

  Future<void> setPolylines() async {
    PolylinePoints? polylinePoints = PolylinePoints(apiKey: GoogleMapApiKeys.apiKey);
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(
          pickUpLocation.value?.latitude.value ?? 0.0,
          pickUpLocation.value?.longitude.value ?? 0.0,
        ),
        destination: PointLatLng(
          destinationLocation.value?.latitude.value ?? 0.0,
          destinationLocation.value?.longitude.value ?? 0.0,
        ),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      polyLines.value = result.points.map((point) => LatLng(point.latitude, point.longitude)).toList();
    } else {
      polyLines.value = [
        LatLng(
          pickUpLocation.value?.latitude.value ?? 0.0,
          pickUpLocation.value?.longitude.value ?? 0.0,
        ),
        LatLng(
          destinationLocation.value?.latitude.value ?? 0.0,
          destinationLocation.value?.longitude.value ?? 0.0,
        ),
      ];
    }
  }

  bool hasDeviated(LatLng current, List<LatLng> route, {double thresholdMeters = 50}) {
    double minDistance = double.infinity;

    for (final point in route) {
      final distance = calculateDistanceMeters(
        current.latitude,
        current.longitude,
        point.latitude,
        point.longitude,
      );
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    return minDistance > thresholdMeters;
  }

  double calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371000;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);

    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_degToRad(lat1)) * cos(_degToRad(lat2)) * (sin(dLon / 2) * sin(dLon / 2));

    final c = 2 * asin(sqrt(a));
    return earthRadius * c;
  }

  double _degToRad(double deg) => deg * (pi / 180.0);

  Future<void> calculateRoute() async {
    if (pickUpLocation.value != null && destinationLocation.value != null) {
      isRecalculatingRoute = true;
      try {
        await setPolylines();
        polyline.value = Polyline(
          polylineId: PolylineId("route"),
          color: Get.isDarkMode ? Colors.white70 : Colors.black,
          width: 4,
          points: polyLines,
        );
      } finally {
        isRecalculatingRoute = false;
      }
    }
  }

  void trimPolyline(LatLng current) {
    if (polyLines.isEmpty) return;

    // Find nearest route point to current location within a lookahead window
    int nearestIndex = 0;
    double minDistance = double.infinity;

    int searchLimit = polyLines.length > 20 ? 20 : polyLines.length;

    for (int i = 0; i < searchLimit; i++) {
      final distance = calculateDistanceMeters(
        current.latitude,
        current.longitude,
        polyLines[i].latitude,
        polyLines[i].longitude,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearestIndex = i;
      }
    }

    if (minDistance < 50) {
      polyLines.value = polyLines.sublist(nearestIndex);
    }

    // Recreate polyline object to trigger UI update
    if (polyline.value != null) {
      polyline.value = Polyline(
        polylineId: polyline.value!.polylineId,
        color: polyline.value!.color,
        width: polyline.value!.width,
        points: polyLines,
      );
    }
  }
}
