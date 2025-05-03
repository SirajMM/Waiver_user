// To parse this JSON data, do
//
//     final getFavoriteDriversResponseModel = getFavoriteDriversResponseModelFromJson(jsonString);

import 'dart:convert';

import 'package:get/get.dart';

GetFavoriteDriversResponseModel getFavoriteDriversResponseModelFromJson(
        String str) =>
    GetFavoriteDriversResponseModel.fromJson(json.decode(str));

String getFavoriteDriversResponseModelToJson(
        GetFavoriteDriversResponseModel data) =>
    json.encode(data.toJson());

class GetFavoriteDriversResponseModel {
  int? status;
  String? message;
  List<FavoriteDriverData>? data;

  GetFavoriteDriversResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory GetFavoriteDriversResponseModel.fromJson(Map<String, dynamic> json) =>
      GetFavoriteDriversResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<FavoriteDriverData>.from(
                json["data"]!.map((x) => FavoriteDriverData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class FavoriteDriverData {
  String? id;
  dynamic driverName;
  String? rating;
  String? driverType;
  bool? isOnline;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? user;
  String? driver;
  RxBool? isDeleteButtonLoading;
  String? driverProfileImage;

  FavoriteDriverData({
    this.id,
    this.driverName,
    this.driverType,
    this.rating,
    this.isOnline,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.driver,
    this.driverProfileImage,
    this.isDeleteButtonLoading,
  });

  factory FavoriteDriverData.fromJson(Map<String, dynamic> json) =>
      FavoriteDriverData(
        id: json["id"],
        driverName: json["driver_name"],
        rating: json["rating"].toString(),
        isOnline: json["is_online"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"],
        driver: json["driver"],
        driverProfileImage: json["driver_profile_image"],
        isDeleteButtonLoading: RxBool(false),
        driverType: json["driver_type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "driver_name": driverName,
        "rating": double.tryParse(rating ?? '') ?? 0.0,
        "is_online": isOnline,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "user": user,
        "driver": driver,
        "driver_profile_image": driverProfileImage,
        "driver_type": driverType,
      };
}
