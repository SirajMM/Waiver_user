import 'dart:convert';

import 'package:get/get.dart';

import '../booking/booking_model.dart';

GetRidesResponseModel getRidesResponseModelFromJson(String str) =>
    GetRidesResponseModel.fromJson(json.decode(str));

String getRidesResponseModelToJson(GetRidesResponseModel data) => json.encode(data.toJson());

class GetRidesResponseModel {
  int? status;
  String? message;
  RideData? data;

  GetRidesResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory GetRidesResponseModel.fromJson(Map<String, dynamic> json) => GetRidesResponseModel(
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
  int? count;
  String? next;
  dynamic previous;
  List<Result>? results;

  RideData({
    this.count,
    this.next,
    this.previous,
    this.results,
  });

  factory RideData.fromJson(Map<String, dynamic> json) => RideData(
        count: json["count"],
        next: json["next"],
        previous: json["previous"],
        results: json["results"] == null
            ? []
            : List<Result>.from(json["results"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "next": next,
        "previous": previous,
        "results": results == null ? [] : List<dynamic>.from(results!.map((x) => x.toJson())),
      };
}

class Result {
  String? id;
  String? driverId;
  String? startLocation;
  String? endLocation;
  String? startLocationLat;
  String? startLocationLong;
  String? endLocationLat;
  String? endLocationLong;
  DateTime? startTime;
  dynamic endTime;
  int? duration;
  String? distance;
  String? rideStatus;
  String? rideType;
  String? fare;
  String? referralDiscount;
  String? total;
  String? driverProfileImage;
  bool? isPaid;
  RxBool? isFavDriver;
  String? rating;
  RxBool? isFaveIconLoading;
  dynamic paidTime;
  dynamic created;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? driver;
  String? passenger;
  String? userVehicle;
  String? driverType;

  Result({
    this.id,
    this.driverId,
    this.startLocation,
    this.endLocation,
    this.startLocationLat,
    this.startLocationLong,
    this.endLocationLat,
    this.endLocationLong,
    this.startTime,
    this.endTime,
    this.driverProfileImage,
    this.duration,
    this.distance,
    this.rideStatus,
    this.rideType,
    this.fare,
    this.referralDiscount,
    this.total,
    this.isPaid,
    this.isFavDriver,
    this.isFaveIconLoading,
    this.paidTime,
    this.created,
    this.createdAt,
    this.updatedAt,
    this.driver,
    this.passenger,
    this.userVehicle,
    this.rating,
    this.driverType,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        id: json["id"],
        driverId: json["driver_id"],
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
        driverProfileImage: json["driver_profile_image"],
        fare: json["fare"].toString(),
        referralDiscount: json["referral_discount"].toString(),
        total: json["total"].toString(),
        isPaid: json["is_paid"],
        isFavDriver: RxBool(json["is_favourite_driver"]),
        isFaveIconLoading: RxBool(false),
        paidTime: json["paid_time"],
        rating: json["rating"].toString(),
        created: json["created"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        driver: json["driver"],
        passenger: json["passenger"],
        userVehicle: json["user_vehicle"],
        driverType: json["driver_type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "driver_id": driverId,
        "start_location": startLocation,
        "end_location": endLocation,
        "start_location_lat": startLocationLat,
        "start_location_long": startLocationLong,
        "end_location_lat": endLocationLat,
        "driver_profile_image": driverProfileImage,
        "end_location_long": endLocationLong,
        "start_time": startTime?.toIso8601String(),
        "end_time": endTime,
        "duration": duration,
        "distance": distance,
        "ride_status": rideStatus,
        "ride_type": rideType,
        "fare": fare,
        "referral_discount": referralDiscount,
        "total": total,
        "is_paid": isPaid,
        "is_favourite_driver": isFavDriver!.value,
        "paid_time": paidTime,
        "created": created,
        "rating": rating,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "driver": driver,
        "passenger": passenger,
        "user_vehicle": userVehicle,
        "driver_type": driverType,
      };
  String get statusLabel {
    switch (rideStatus) {
      case 'PDG':
        return 'Pending';
      case 'PCD':
        return 'Paid';
      case 'FLD':
        return 'Failed';
      default:
        return rideStatus ?? '';
    }
  }
  // String get paymentLabel {
  //   switch (paymentType) {
  //     case 'CSH': return 'Cash';
  //     case 'ONL': return 'Online';
  //     case 'WLT': return 'Wallet';
  //     default:    return paymentType;
  //   }
  // }
}

// Function to parse JSON data for adding a favorite driver response
AddFavoriteDriverResponseModel addFavoriteDriverResponseModelFromJson(String str) =>
    AddFavoriteDriverResponseModel.fromJson(json.decode(str));

String addFavoriteDriverResponseModelToJson(AddFavoriteDriverResponseModel data) =>
    json.encode(data.toJson());

// Response model for adding a favorite driver
class AddFavoriteDriverResponseModel {
  int? status;
  String? message;
  Data? data;

  AddFavoriteDriverResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory AddFavoriteDriverResponseModel.fromJson(Map<String, dynamic> json) =>
      AddFavoriteDriverResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}
