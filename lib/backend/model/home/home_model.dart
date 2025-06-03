import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

class TripType {
  String text;
  String image;
  String typeCode;

  TripType({
    required this.text,
    required this.image,
    required this.typeCode,
  });
}

class TripsLocations extends Equatable {
  final RxString name;
  final RxDouble latitude;
  final RxDouble longitude;

  TripsLocations({
    required String name,
    required double latitude,
    required double longitude,
  })  : name = name.obs,
        latitude = latitude.obs,
        longitude = longitude.obs;

  @override
  List<Object> get props => [
        name.value,
        latitude.value,
        longitude.value,
      ];
}

class DropLocations extends Equatable {
  final RxString name;
  final RxDouble latitude;
  final RxDouble longitude;

  DropLocations({
    required String name,
    required double latitude,
    required double longitude,
  })  : name = name.obs,
        latitude = latitude.obs,
        longitude = longitude.obs;

  @override
  List<Object> get props => [
        name.value,
        latitude.value,
        longitude.value,
      ];
}

class DropSuggestionModel {
  String dropLocation;
  String dropAddress;

  DropSuggestionModel({
    required this.dropLocation,
    required this.dropAddress,
  });
}

GoogleLocationResponse googleLocationResponseFromJson(String str) =>
    GoogleLocationResponse.fromJson(json.decode(str));

String googleLocationResponseToJson(GoogleLocationResponse data) =>
    json.encode(data.toJson());

class GoogleLocationResponse {
  PlusCode? plusCode;
  List<Result>? results;
  String? status;

  GoogleLocationResponse({
    this.plusCode,
    this.results,
    this.status,
  });

  factory GoogleLocationResponse.fromJson(Map<String, dynamic> json) =>
      GoogleLocationResponse(
        plusCode: json["plus_code"] == null
            ? null
            : PlusCode.fromJson(json["plus_code"]),
        results: json["results"] == null
            ? []
            : List<Result>.from(
                json["results"]!.map((x) => Result.fromJson(x))),
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "plus_code": plusCode?.toJson(),
        "results": results == null
            ? []
            : List<dynamic>.from(results!.map((x) => x.toJson())),
        "status": status,
      };
}

class PlusCode {
  String? compoundCode;
  String? globalCode;

  PlusCode({
    this.compoundCode,
    this.globalCode,
  });

  factory PlusCode.fromJson(Map<String, dynamic> json) => PlusCode(
        compoundCode: json["compound_code"],
        globalCode: json["global_code"],
      );

  Map<String, dynamic> toJson() => {
        "compound_code": compoundCode,
        "global_code": globalCode,
      };
}

class Result {
  List<AddressComponent>? addressComponents;
  String? formattedAddress;
  Geometry? geometry;
  String? placeId;
  PlusCode? plusCode;
  List<String>? types;

  Result({
    this.addressComponents,
    this.formattedAddress,
    this.geometry,
    this.placeId,
    this.plusCode,
    this.types,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        addressComponents: json["address_components"] == null
            ? []
            : List<AddressComponent>.from(json["address_components"]!
                .map((x) => AddressComponent.fromJson(x))),
        formattedAddress: json["formatted_address"],
        geometry: json["geometry"] == null
            ? null
            : Geometry.fromJson(json["geometry"]),
        placeId: json["place_id"],
        plusCode: json["plus_code"] == null
            ? null
            : PlusCode.fromJson(json["plus_code"]),
        types: json["types"] == null
            ? []
            : List<String>.from(json["types"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "address_components": addressComponents == null
            ? []
            : List<dynamic>.from(addressComponents!.map((x) => x.toJson())),
        "formatted_address": formattedAddress,
        "geometry": geometry?.toJson(),
        "place_id": placeId,
        "plus_code": plusCode?.toJson(),
        "types": types == null ? [] : List<dynamic>.from(types!.map((x) => x)),
      };
}

class AddressComponent {
  String? longName;
  String? shortName;
  List<String>? types;

  AddressComponent({
    this.longName,
    this.shortName,
    this.types,
  });

  factory AddressComponent.fromJson(Map<String, dynamic> json) =>
      AddressComponent(
        longName: json["long_name"],
        shortName: json["short_name"],
        types: json["types"] == null
            ? []
            : List<String>.from(json["types"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "long_name": longName,
        "short_name": shortName,
        "types": types == null ? [] : List<dynamic>.from(types!.map((x) => x)),
      };
}

class Geometry {
  Location? location;
  LocationType? locationType;
  Bounds? viewport;
  Bounds? bounds;

  Geometry({
    this.location,
    this.locationType,
    this.viewport,
    this.bounds,
  });

  factory Geometry.fromJson(Map<String, dynamic> json) => Geometry(
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        locationType: locationTypeValues.map[json["location_type"]],
        viewport:
            json["viewport"] == null ? null : Bounds.fromJson(json["viewport"]),
        bounds: json["bounds"] == null ? null : Bounds.fromJson(json["bounds"]),
      );

  Map<String, dynamic> toJson() => {
        "location": location?.toJson(),
        "location_type": locationTypeValues.reverse[locationType],
        "viewport": viewport?.toJson(),
        "bounds": bounds?.toJson(),
      };
}

class Bounds {
  Location? northeast;
  Location? southwest;

  Bounds({
    this.northeast,
    this.southwest,
  });

  factory Bounds.fromJson(Map<String, dynamic> json) => Bounds(
        northeast: json["northeast"] == null
            ? null
            : Location.fromJson(json["northeast"]),
        southwest: json["southwest"] == null
            ? null
            : Location.fromJson(json["southwest"]),
      );

  Map<String, dynamic> toJson() => {
        "northeast": northeast?.toJson(),
        "southwest": southwest?.toJson(),
      };
}

class Location {
  double? lat;
  double? lng;

  Location({
    this.lat,
    this.lng,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        lat: json["lat"]?.toDouble(),
        lng: json["lng"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
      };
}

enum LocationType { APPROXIMATE, GEOMETRIC_CENTER }

final locationTypeValues = EnumValues({
  "APPROXIMATE": LocationType.APPROXIMATE,
  "GEOMETRIC_CENTER": LocationType.GEOMETRIC_CENTER
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

OrderDetailsModel orderDetailsModelFromJson(String str) =>
    OrderDetailsModel.fromJson(json.decode(str));

String orderDetailsModelToJson(OrderDetailsModel data) =>
    json.encode(data.toJson());

class OrderDetailsModel {
  String? startLocLat;
  String? rideId;
  String? endLocLat;
  String? endLoc;
  String? passengerId;
  String? startLoc;
  DateTime? bookingTime;
  String? startLocLong;
  String? endLocLong;
  String? rideStatus;
  String? paymentType;
  String? title;
  String? body;

  OrderDetailsModel({
    this.startLocLat,
    this.rideId,
    this.endLocLat,
    this.endLoc,
    this.passengerId,
    this.startLoc,
    this.bookingTime,
    this.startLocLong,
    this.endLocLong,
    this.rideStatus,
    this.paymentType,
    this.title,
    this.body,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) =>
      OrderDetailsModel(
        startLocLat: json["start_loc_lat"],
        rideId: json["ride_id"],
        endLocLat: json["end_loc_lat"],
        endLoc: json["end_loc"],
        passengerId: json["passenger_id"],
        startLoc: json["start_loc"],
        bookingTime: json["booking_time"] == null
            ? null
            : DateTime.parse(json["booking_time"]),
        startLocLong: json["start_loc_long"],
        endLocLong: json["end_loc_long"],
        rideStatus: json["ride_status"],
        paymentType: json["payment_type"],
        title: json["title"],
        body: json["body"],
      );

  Map<String, dynamic> toJson() => {
        "start_loc_lat": startLocLat,
        "ride_id": rideId,
        "end_loc_lat": endLocLat,
        "end_loc": endLoc,
        "passenger_id": passengerId,
        "start_loc": startLoc,
        "booking_time": bookingTime?.toIso8601String(),
        "start_loc_long": startLocLong,
        "end_loc_long": endLocLong,
        "ride_status": rideStatus,
        "payment_type": paymentType,
        "title": title,
        "body": body,
      };
}

// To parse this JSON data, do
//
//     final getDriverPostionResponseModel = getDriverPostionResponseModelFromJson(jsonString);

GetDriverPostionResponseModel getDriverPostionResponseModelFromJson(
        String str) =>
    GetDriverPostionResponseModel.fromJson(json.decode(str));

String getDriverPostionResponseModelToJson(
        GetDriverPostionResponseModel data) =>
    json.encode(data.toJson());

class GetDriverPostionResponseModel {
  String? msgType;
  double? currentLocLat;
  double? currentLocLong;
  String? rideStatus;
  String? sender;
  String? recipient;

  GetDriverPostionResponseModel({
    this.msgType,
    this.currentLocLat,
    this.currentLocLong,
    this.rideStatus,
    this.sender,
    this.recipient,
  });

  factory GetDriverPostionResponseModel.fromJson(Map<String, dynamic> json) =>
      GetDriverPostionResponseModel(
        msgType: json["msg_type"],
        currentLocLat: json["current_loc_lat"]?.toDouble(),
        currentLocLong: json["current_loc_long"]?.toDouble(),
        rideStatus: json["ride_status"],
        sender: json["sender"],
        recipient: json["recipient"],
      );

  Map<String, dynamic> toJson() => {
        "msg_type": msgType,
        "current_loc_lat": currentLocLat,
        "current_loc_long": currentLocLong,
        "ride_status": rideStatus,
        "sender": sender,
        "recipient": recipient,
      };
}

CancelRideModel cancelRideFromJson(String str) =>
    CancelRideModel.fromJson(json.decode(str));

String cancelRideToJson(CancelRideModel data) => json.encode(data.toJson());

class CancelRideModel {
  int? status;
  String? message;
  CancelRideData? data;

  CancelRideModel({
    this.status,
    this.message,
    this.data,
  });

  factory CancelRideModel.fromJson(Map<String, dynamic> json) =>
      CancelRideModel(
        status: json["status"],
        message: json["message"],
        data:
            json["data"] == null ? null : CancelRideData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class CancelRideData {
  CancelRideData();

  factory CancelRideData.fromJson(Map<String, dynamic> json) =>
      CancelRideData();

  Map<String, dynamic> toJson() => {};
}
// To parse this JSON data, do
//
//     final paymentSuccessModel = paymentSuccessModelFromJson(jsonString);

PaymentSuccessModel paymentSuccessModelFromJson(String str) =>
    PaymentSuccessModel.fromJson(json.decode(str));

String paymentSuccessModelToJson(PaymentSuccessModel data) =>
    json.encode(data.toJson());

class PaymentSuccessModel {
  int? status;
  String? message;
  PaymentSuccessData? data;

  PaymentSuccessModel({
    this.status,
    this.message,
    this.data,
  });

  factory PaymentSuccessModel.fromJson(Map<String, dynamic> json) =>
      PaymentSuccessModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : PaymentSuccessData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class PaymentSuccessData {
  PaymentSuccessData();

  factory PaymentSuccessData.fromJson(Map<String, dynamic> json) =>
      PaymentSuccessData();

  Map<String, dynamic> toJson() => {};
}
// To parse this JSON data, do
//
//     final paymentChangeModel = paymentChangeModelFromJson(jsonString);

PaymentChangeModel paymentChangeModelFromJson(String str) =>
    PaymentChangeModel.fromJson(json.decode(str));

String paymentChangeModelToJson(PaymentChangeModel data) =>
    json.encode(data.toJson());

class PaymentChangeModel {
  int? status;
  String? message;
  PaymentChangeModelData? data;

  PaymentChangeModel({
    this.status,
    this.message,
    this.data,
  });

  factory PaymentChangeModel.fromJson(Map<String, dynamic> json) =>
      PaymentChangeModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : PaymentChangeModelData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class PaymentChangeModelData {
  String? paymentType;

  PaymentChangeModelData({
    this.paymentType,
  });

  factory PaymentChangeModelData.fromJson(Map<String, dynamic> json) =>
      PaymentChangeModelData(
        paymentType: json["payment_type"],
      );

  Map<String, dynamic> toJson() => {
        "payment_type": paymentType,
      };
}

// To parse this JSON data, do
//
//     final getPaymentDetails = getPaymentDetailsFromJson(jsonString);

GetPaymentDetails getPaymentDetailsFromJson(String str) =>
    GetPaymentDetails.fromJson(json.decode(str));

String getPaymentDetailsToJson(GetPaymentDetails data) =>
    json.encode(data.toJson());

class GetPaymentDetails {
  int? status;
  String? message;
  PaymentDetailsData? data;

  GetPaymentDetails({
    this.status,
    this.message,
    this.data,
  });

  factory GetPaymentDetails.fromJson(Map<String, dynamic> json) =>
      GetPaymentDetails(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : PaymentDetailsData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class PaymentDetailsData {
  String? id;
  String? razorpayOrderId;
  String? fare;
  String? tip;
  String? promo;
  String? tax;
  String? total;
  String? waiverCharge;
  String? status;
  String? paymentType;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? ride;

  PaymentDetailsData({
    this.id,
    this.razorpayOrderId,
    this.fare,
    this.tip,
    this.promo,
    this.tax,
    this.total,
    this.waiverCharge,
    this.status,
    this.paymentType,
    this.createdAt,
    this.updatedAt,
    this.ride,
  });

  factory PaymentDetailsData.fromJson(Map<String, dynamic> json) =>
      PaymentDetailsData(
        id: json["id"],
        razorpayOrderId: json["razorpay_order_id"],
        fare: json["fare"],
        tip: json["tip"],
        promo: json["promo"],
        tax: json["tax"],
        total: json["total"],
        waiverCharge: json["waiver_charge"],
        status: json["status"],
        paymentType: json["payment_type"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        ride: json["ride"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "razorpay_order_id": razorpayOrderId,
        "fare": fare,
        "tip": tip,
        "promo": promo,
        "tax": tax,
        "total": total,
        "waiver_charge": waiverCharge,
        "status": status,
        "payment_type": paymentType,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "ride": ride,
      };
}
