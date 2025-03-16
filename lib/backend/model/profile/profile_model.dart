import 'dart:convert';
import 'dart:ui';

import 'package:get/get.dart';
// To parse this JSON data, do
//
//     final getProfileResponseModel = getProfileResponseModelFromJson(jsonString);

GetProfileResponseModel getProfileResponseModelFromJson(String str) =>
    GetProfileResponseModel.fromJson(json.decode(str));

String getProfileResponseModelToJson(GetProfileResponseModel data) =>
    json.encode(data.toJson());

class GetProfileResponseModel {
  int? status;
  String? message;
  ProfileData? data;

  GetProfileResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory GetProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      GetProfileResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : ProfileData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class ProfileData {
  String? fullname;
  String? email;
  String? referralCode;
  String? phone;
  String? gender;
  DateTime? dob;
  DateTime? createdAt;

  ProfileData({
    this.fullname,
    this.email,
    this.referralCode,
    this.phone,
    this.gender,
    this.dob,
    this.createdAt,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
        fullname: json["fullname"],
        email: json["email"],
        referralCode: json["referral_code"],
        phone: json["phone"],
        gender: json["gender"],
        dob: json["dob"] == null ? null : DateTime.parse(json["dob"]),
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
      );

  Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "email": email,
        "referral_code": referralCode,
        "phone": phone,
        "gender": gender,
        "dob":
            "${dob!.year.toString().padLeft(4, '0')}-${dob!.month.toString().padLeft(2, '0')}-${dob!.day.toString().padLeft(2, '0')}",
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
      };
}

class ProfileItemModel {
  String? title;
  String? titleData;
  String? icon;
  bool? isEditable;
  VoidCallback? onTap;
  ProfileItemModel({
    this.title,
    this.icon,
    this.titleData,
    this.isEditable,
    this.onTap,
  });
}

GetVehicles getVehiclesFromJson(String str) =>
    GetVehicles.fromJson(json.decode(str));

String getVehiclesToJson(GetVehicles data) => json.encode(data.toJson());

class GetVehicles {
  int? status;
  String? message;
  List<VehicleData>? data;

  GetVehicles({
    this.status,
    this.message,
    this.data,
  });

  factory GetVehicles.fromJson(Map<String, dynamic> json) => GetVehicles(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<VehicleData>.from(
                json["data"]!.map((x) => VehicleData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class VehicleData {
  String? id;
  String? name;
  String? registrationNumber;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? user;
  int? vehicleType;
  RxBool isDeleteButtonLoading;

  VehicleData({
    this.id,
    this.name,
    this.registrationNumber,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.vehicleType,
    required this.isDeleteButtonLoading,
  });

  factory VehicleData.fromJson(Map<String, dynamic> json) => VehicleData(
        id: json["id"],
        name: json["name"],
        registrationNumber: json["registration_number"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"],
        vehicleType: json["vehicle_type"],
        isDeleteButtonLoading: RxBool(false),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "registration_number": registrationNumber,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "user": user,
        "vehicle_type": vehicleType,
      };
}

// To parse this JSON data, do
//
//     final ediProfileResponseModel = ediProfileResponseModelFromJson(jsonString);

EditProfileResponseModel editProfileResponseModelFromJson(String str) =>
    EditProfileResponseModel.fromJson(json.decode(str));

String editProfileResponseModelToJson(EditProfileResponseModel data) =>
    json.encode(data.toJson());

class EditProfileResponseModel {
  int? status;
  String? message;
  EditProfileData? data;

  EditProfileResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory EditProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      EditProfileResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : EditProfileData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class EditProfileData {
  String? fullname;
  dynamic gender;
  dynamic dob;

  EditProfileData({
    this.fullname,
    this.gender,
    this.dob,
  });

  factory EditProfileData.fromJson(Map<String, dynamic> json) =>
      EditProfileData(
        fullname: json["fullname"],
        gender: json["gender"],
        dob: json["dob"],
      );

  Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "gender": gender,
        "dob": dob,
      };
}
