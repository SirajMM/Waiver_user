// To parse this JSON data, do
//
//     final bookRideResponse = bookRideResponseFromJson(jsonString);

import 'dart:convert';

BookRideResponse bookRideResponseFromJson(String str) => BookRideResponse.fromJson(json.decode(str));

String bookRideResponseToJson(BookRideResponse data) => json.encode(data.toJson());

class BookRideResponse {
  int? status;
  String? message;
  BookRideData? data;

  BookRideResponse({
    this.status,
    this.message,
    this.data,
  });

  factory BookRideResponse.fromJson(Map<String, dynamic> json) => BookRideResponse(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : BookRideData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class BookRideData {
  String? id;
  String? startLocation;
  String? endLocation;
  String? startLocationLat;
  String? startLocationLong;
  String? endLocationLat;
  String? endLocationLong;
  DateTime? startTime;
  DateTime? endTime;
  int? duration;
  String? distance;
  String? rideStatus;
  String? rideType;
  String? amount;
  bool? isPaid;
  DateTime? paidTime;
  DateTime? created;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic driver;
  String? passenger;
  String? userVehicle;
  String? driverType;

  BookRideData({
    this.id,
    this.startLocation,
    this.endLocation,
    this.startLocationLat,
    this.startLocationLong,
    this.endLocationLat,
    this.endLocationLong,
    this.startTime,
    this.endTime,
    this.duration,
    this.distance,
    this.rideStatus,
    this.rideType,
    this.amount,
    this.isPaid,
    this.paidTime,
    this.created,
    this.createdAt,
    this.updatedAt,
    this.driver,
    this.passenger,
    this.userVehicle,
    this.driverType,
  });

  factory BookRideData.fromJson(Map<String, dynamic> json) => BookRideData(
        id: json["id"],
        startLocation: json["start_location"],
        endLocation: json["end_location"],
        startLocationLat: json["start_location_lat"],
        startLocationLong: json["start_location_long"],
        endLocationLat: json["end_location_lat"],
        endLocationLong: json["end_location_long"],
        startTime: json["start_time"] == null ? null : DateTime.parse(json["start_time"]),
        endTime: json["end_time"] == null ? null : DateTime.parse(json["end_time"]),
        duration: json["duration"],
        distance: json["distance"],
        rideStatus: json["ride_status"],
        rideType: json["ride_type"],
        amount: json["amount"],
        isPaid: json["is_paid"],
        paidTime: json["paid_time"],
        created: json["created"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        driver: json["driver"],
        passenger: json["passenger"],
        userVehicle: json["user_vehicle"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "start_location": startLocation,
        "end_location": endLocation,
        "start_location_lat": startLocationLat,
        "start_location_long": startLocationLong,
        "end_location_lat": endLocationLat,
        "end_location_long": endLocationLong,
        "start_time": startTime?.toIso8601String(),
        "end_time": endTime,
        "duration": duration,
        "distance": distance,
        "ride_status": rideStatus,
        "ride_type": rideType,
        "amount": amount,
        "is_paid": isPaid,
        "paid_time": paidTime,
        "created": created,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "driver": driver,
        "passenger": passenger,
        "user_vehicle": userVehicle,
      };
}

// To parse this JSON data, do
//
//     final driverLocationModel = driverLocationModelFromJson(jsonString);

DriverLocationModel driverLocationModelFromJson(String str) =>
    DriverLocationModel.fromJson(json.decode(str));

String driverLocationModelToJson(DriverLocationModel data) => json.encode(data.toJson());

class DriverLocationModel {
  String? msgType;
  String? passengerId;
  String? currentLocLong;
  String? currentLocLat;

  DriverLocationModel({
    this.msgType,
    this.passengerId,
    this.currentLocLong,
    this.currentLocLat,
  });

  factory DriverLocationModel.fromJson(Map<String, dynamic> json) => DriverLocationModel(
        msgType: json["msg_type"],
        passengerId: json["passenger_id"],
        currentLocLong: json["current_loc_long"],
        currentLocLat: json["current_loc_lat"],
      );

  Map<String, dynamic> toJson() => {
        "msg_type": msgType,
        "passenger_id": passengerId,
        "current_loc_long": currentLocLong,
        "current_loc_lat": currentLocLat,
      };
}

// To parse this JSON data, do
//
//     final rideDetailsResponseModel = rideDetailsResponseModelFromJson(jsonString);

class RideDetailsResponseModel {
  int? status;
  String? message;
  RideData? data;

  RideDetailsResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory RideDetailsResponseModel.fromRawJson(String str) =>
      RideDetailsResponseModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RideDetailsResponseModel.fromJson(Map<String, dynamic> json) => RideDetailsResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : RideData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class RideData {
  String? id;
  String? driverName;
  String? rating;
  bool? isFavourite;
  String? vehicle;
  String? phone;
  Location? location;
  String? profileImage;
  String? startLocation;
  String? endLocation;
  String? startLocationLat;
  String? startLocationLong;
  String? endLocationLat;
  String? endLocationLong;
  DateTime? startTime;
  DateTime? endTime;
  int? duration;
  String? distance;
  dynamic returnDistance;
  String? rideStatus;
  String? rideType;
  String? amount;
  String? fare;
  bool? isPaid;
  dynamic paidTime;
  dynamic created;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? driver;
  String? passenger;
  String? userVehicle;
  String? referralDiscount;
  String? total;

  RideData({
    this.id,
    this.driverName,
    this.rating,
    this.isFavourite,
    this.vehicle,
    this.phone,
    this.location,
    this.profileImage,
    this.startLocation,
    this.endLocation,
    this.startLocationLat,
    this.startLocationLong,
    this.endLocationLat,
    this.endLocationLong,
    this.startTime,
    this.endTime,
    this.duration,
    this.distance,
    this.returnDistance,
    this.rideStatus,
    this.rideType,
    this.amount,
    this.fare,
    this.isPaid,
    this.paidTime,
    this.created,
    this.createdAt,
    this.updatedAt,
    this.driver,
    this.passenger,
    this.userVehicle,
    this.referralDiscount,
    this.total,
  });

  factory RideData.fromRawJson(String str) => RideData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RideData.fromJson(Map<String, dynamic> json) => RideData(
        id: json["id"],
        driverName: json["driver_name"],
        rating: json["rating"].toString(),
        isFavourite: json["is_favourite"],
        vehicle: json["vehicle"],
        phone: json["phone"],
        location: json["location"] == null ? null : Location.fromJson(json["location"]),
        profileImage: json["profile_image"],
        startLocation: json["start_location"],
        endLocation: json["end_location"],
        startLocationLat: json["start_location_lat"],
        startLocationLong: json["start_location_long"],
        endLocationLat: json["end_location_lat"],
        endLocationLong: json["end_location_long"],
        startTime: json["start_time"] == null ? null : DateTime.parse(json["start_time"]),
        endTime: json["end_time"] == null ? null : DateTime.parse(json["end_time"]),
        duration: json["duration"],
        distance: json["distance"],
        returnDistance: json["return_distance"],
        rideStatus: json["ride_status"],
        rideType: json["ride_type"],
        amount: json["amount"],
        fare: json["fare"],
        isPaid: json["is_paid"],
        paidTime: json["paid_time"],
        created: json["created"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        driver: json["driver"],
        passenger: json["passenger"],
        userVehicle: json["user_vehicle"],
        referralDiscount: json["referral_discount"],
        total: json["total"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "driver_name": driverName,
        "rating": rating,
        "is_favourite": isFavourite,
        "vehicle": vehicle,
        "phone": phone,
        "location": location?.toJson(),
        "profile_image": profileImage,
        "start_location": startLocation,
        "end_location": endLocation,
        "start_location_lat": startLocationLat,
        "start_location_long": startLocationLong,
        "end_location_lat": endLocationLat,
        "end_location_long": endLocationLong,
        "start_time": startTime?.toIso8601String(),
        "end_time": endTime?.toIso8601String(),
        "duration": duration,
        "distance": distance,
        "return_distance": returnDistance,
        "ride_status": rideStatus,
        "ride_type": rideType,
        "amount": amount,
        "fare": fare,
        "is_paid": isPaid,
        "paid_time": paidTime,
        "created": created,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "driver": driver,
        "passenger": passenger,
        "user_vehicle": userVehicle,
        "referral_discount": referralDiscount,
        "total": total,
      };
}

class Location {
  int? id;
  String? driverType;
  String? currentLocLat;
  String? currentLocLong;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? driver;

  Location({
    this.id,
    this.driverType,
    this.currentLocLat,
    this.currentLocLong,
    this.createdAt,
    this.updatedAt,
    this.driver,
  });

  factory Location.fromRawJson(String str) => Location.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        id: json["id"],
        driverType: json["driver_type"],
        currentLocLat: json["current_loc_lat"],
        currentLocLong: json["current_loc_long"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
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

class RideDetailsData {
  String? id;
  String? driverName;
  String? rating;
  bool? isFavourite;
  String? vehicle;
  String? phone;
  DriverLocation? location;
  String? startLocation;
  String? endLocation;
  String? startLocationLat;
  String? startLocationLong;
  String? endLocationLat;
  String? endLocationLong;
  DateTime? startTime;
  dynamic endTime;
  String? driverType;
  int? duration;
  String? distance;
  String? rideStatus;
  String? rideType;
  String? amount;
  String? fare;
  String? profileImage;
  bool? isPaid;
  dynamic paidTime;
  dynamic created;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? driver;
  String? passenger;
  dynamic userVehicle;

  RideDetailsData(
      {this.id,
      this.driverName,
      this.rating,
      this.isFavourite,
      this.vehicle,
      this.phone,
      this.location,
      this.startLocation,
      this.endLocation,
      this.startLocationLat,
      this.startLocationLong,
      this.endLocationLat,
      this.endLocationLong,
      this.startTime,
      this.driverType,
      this.endTime,
      this.duration,
      this.distance,
      this.rideStatus,
      this.rideType,
      this.amount,
      this.fare,
      this.isPaid,
      this.paidTime,
      this.created,
      this.createdAt,
      this.updatedAt,
      this.driver,
      this.passenger,
      this.userVehicle,
      this.profileImage});

  factory RideDetailsData.fromJson(Map<String, dynamic> json) => RideDetailsData(
        id: json["id"],
        driverName: json["driver_name"],
        rating: json["rating".toString()],
        isFavourite: json["is_favourite"],
        vehicle: json["vehicle"],
        phone: json["phone"],
        profileImage: json["profile_image"],
        location: json["location"] == null ? null : DriverLocation.fromJson(json["location"]),
        startLocation: json["start_location"],
        endLocation: json["end_location"],
        startLocationLat: json["start_location_lat"],
        startLocationLong: json["start_location_long"],
        endLocationLat: json["end_location_lat"],
        endLocationLong: json["end_location_long"],
        startTime: json["start_time"] == null ? null : DateTime.parse(json["start_time"]),
        endTime: json["end_time"],
        duration: json["duration"],
        distance: json["distance"],
        rideStatus: json["ride_status"],
        rideType: json["ride_type"],
        amount: json["amount"],
        fare: json["fare"],
        isPaid: json["is_paid"],
        paidTime: json["paid_time"],
        created: json["created"],
        driverType: json["driver_type"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        driver: json["driver"],
        passenger: json["passenger"],
        userVehicle: json["user_vehicle"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "driver_name": driverName,
        "rating": double.tryParse(rating ?? '') ?? 0.0,
        "is_favourite": isFavourite,
        "vehicle": vehicle,
        "phone": phone,
        "profile_image": profileImage,
        "location": location?.toJson(),
        "start_location": startLocation,
        "end_location": endLocation,
        "start_location_lat": startLocationLat,
        "start_location_long": startLocationLong,
        "end_location_lat": endLocationLat,
        "end_location_long": endLocationLong,
        "start_time": startTime?.toIso8601String(),
        "end_time": endTime,
        "driver_type": driverType,
        "duration": duration,
        "distance": distance,
        "ride_status": rideStatus,
        "ride_type": rideType,
        "amount": amount,
        "fare": fare,
        "is_paid": isPaid,
        "paid_time": paidTime,
        "created": created,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "driver": driver,
        "passenger": passenger,
        "user_vehicle": userVehicle,
      };
}

RideOtpModel rideOtpModelFromJson(String str) => RideOtpModel.fromJson(json.decode(str));

String rideOtpModelToJson(RideOtpModel data) => json.encode(data.toJson());

class RideOtpModel {
  int? status;
  String? message;
  RideOtpData? data;

  RideOtpModel({
    this.status,
    this.message,
    this.data,
  });

  factory RideOtpModel.fromJson(Map<String, dynamic> json) => RideOtpModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : RideOtpData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class RideOtpData {
  int? otp;

  RideOtpData({
    this.otp,
  });

  factory RideOtpData.fromJson(Map<String, dynamic> json) => RideOtpData(
        otp: json["otp"],
      );

  Map<String, dynamic> toJson() => {
        "otp": otp,
      };
}

class DriverLocation {
  String? currentLocLat;
  String? currentLocLong;
  String? driver;

  DriverLocation({
    this.currentLocLat,
    this.currentLocLong,
    this.driver,
  });

  factory DriverLocation.fromJson(Map<String, dynamic> json) => DriverLocation(
        currentLocLat: json["current_loc_lat"],
        currentLocLong: json["current_loc_long"],
        driver: json["driver"],
      );

  Map<String, dynamic> toJson() => {
        "current_loc_lat": currentLocLat,
        "current_loc_long": currentLocLong,
        "driver": driver,
      };
}
