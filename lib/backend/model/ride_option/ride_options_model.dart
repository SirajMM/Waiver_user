// To parse this JSON data, do
//
//     final rideOptionsResponse = rideOptionsResponseFromJson(jsonString);
import 'dart:convert';

class TripsModeModel {
  String text;
  String subText;
  String code;

  TripsModeModel({
    required this.text,
    required this.subText,
    required this.code,
  });
}

class TripTypeModel {
  String text;
  String image;
  String code;

  TripTypeModel({
    required this.text,
    required this.image,
    required this.code,
  });
}

RideOptionsResponse rideOptionsResponseFromJson(String str) =>
    RideOptionsResponse.fromJson(json.decode(str));

String rideOptionsResponseToJson(RideOptionsResponse data) =>
    json.encode(data.toJson());

class RideOptionsResponse {
  int? status;
  String? message;
  List<RideOptionsData>? data;

  RideOptionsResponse({
    this.status,
    this.message,
    this.data,
  });

  factory RideOptionsResponse.fromJson(Map<String, dynamic> json) =>
      RideOptionsResponse(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<RideOptionsData>.from(
                json["data"]!.map((x) => RideOptionsData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class RideOptionsData {
  String? id;
  String? name;
  String? image;
  int? duration;
  String? subtext;
  double? cost;
  String? type;
  List<Driver>? drivers;

  RideOptionsData({
    this.id,
    this.name,
    this.image,
    this.duration,
    this.cost,
    this.type,
    this.subtext,
    this.drivers,
  });

  factory RideOptionsData.fromJson(Map<String, dynamic> json) =>
      RideOptionsData(
        id: json["id"],
        name: json["name"],
        image: json["image"],
        subtext: json["subtext"],
        duration: json["duration"],
        cost: json["cost"],
        type: json["type"],
        drivers: json["drivers"] == null
            ? []
            : List<Driver>.from(
                json["drivers"]!.map((x) => Driver.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "image": image,
        "duration": duration,
        "cost": cost,
        "type": type,
        "drivers": drivers == null
            ? []
            : List<dynamic>.from(drivers!.map((x) => x.toJson())),
      };
}

class PaymentMethodData {
  String? name;
  String? image;
  String? subtext;

  PaymentMethodData({
    this.name,
    this.image,
    this.subtext,
  });

  factory PaymentMethodData.fromJson(Map<String, dynamic> json) =>
      PaymentMethodData(
        name: json["name"],
        image: json["image"],
        subtext: json["subtext"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "image": image,
      };
}

class Driver {
  int? id;
  String? driverType;
  String? currentLocLat;
  String? currentLocLong;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? driver;

  Driver({
    this.id,
    this.driverType,
    this.currentLocLat,
    this.currentLocLong,
    this.createdAt,
    this.updatedAt,
    this.driver,
  });

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
        id: json["id"],
        driverType: json["driver_type"],
        currentLocLat: json["current_loc_lat"],
        currentLocLong: json["current_loc_long"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        driver: json["driver"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "driver_type": driverType,
        "current_loc_lat": currentLocLat,
        "current_loc_long": currentLocLong,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "driver": driver,
      };
}

BookRideRequest bookRideRequestFromJson(String str) =>
    BookRideRequest.fromJson(json.decode(str));

String bookRideRequestToJson(BookRideRequest data) =>
    json.encode(data.toJson());

class BookRideRequest {
  String? startLocLong;
  String? startLocLat;
  String? endLocLong;
  String? endLocLat;
  String? rideType;
  String? driverType;

  BookRideRequest({
    this.startLocLong,
    this.startLocLat,
    this.endLocLong,
    this.endLocLat,
    this.rideType,
    this.driverType,
  });

  factory BookRideRequest.fromJson(Map<String, dynamic> json) =>
      BookRideRequest(
        startLocLong: json["start_loc_long"],
        startLocLat: json["start_loc_lat"],
        endLocLong: json["end_loc_long"],
        endLocLat: json["end_loc_lat"],
        rideType: json["ride_type"],
        driverType: json["driver_type"],
      );

  Map<String, dynamic> toJson() => {
        "start_loc_long": startLocLong,
        "start_loc_lat": startLocLat,
        "end_loc_long": endLocLong,
        "end_loc_lat": endLocLat,
        "ride_type": rideType,
        "driver_type": driverType,
      };
}
