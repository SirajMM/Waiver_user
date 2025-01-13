import 'dart:convert';

import 'package:get/get_rx/src/rx_types/rx_types.dart';

class BookingOptionsModel {
  String rideIcon;
  String rideType;
  String rideTypeDescription;
  String rideFare;
  String rideTime;
  String onTapColor;

  BookingOptionsModel(
      {required this.rideIcon,
      required this.rideType,
      required this.rideTypeDescription,
      required this.rideFare,
      required this.rideTime,
      required this.onTapColor});
}

GetVehicleTypeResponseModel getVehicleTypeResponseModelFromJson(String str) =>
    GetVehicleTypeResponseModel.fromJson(json.decode(str));

String getVehicleTypeResponseModelToJson(GetVehicleTypeResponseModel data) =>
    json.encode(data.toJson());

class GetVehicleTypeResponseModel {
  int? status;
  String? message;
  List<VehicleType>? data;

  GetVehicleTypeResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory GetVehicleTypeResponseModel.fromJson(Map<String, dynamic> json) =>
      GetVehicleTypeResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<VehicleType>.from(
                json["data"]!.map((x) => VehicleType.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class VehicleType {
  int? id;
  String? name;
  RxBool isSelected = false.obs;

  VehicleType({
    this.id,
    this.name,
  });

  factory VehicleType.fromJson(Map<String, dynamic> json) => VehicleType(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

AddvehicleResponseModel addvehicleResponseModelFromJson(String str) =>
    AddvehicleResponseModel.fromJson(json.decode(str));

String addvehicleResponseModelToJson(AddvehicleResponseModel data) =>
    json.encode(data.toJson());

class AddvehicleResponseModel {
  int? status;
  String? message;
  Data? data;

  AddvehicleResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory AddvehicleResponseModel.fromJson(Map<String, dynamic> json) =>
      AddvehicleResponseModel(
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

class Data {
  String? id;
  String? name;
  String? registrationNumber;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? vehicleType;

  Data({
    this.id,
    this.name,
    this.registrationNumber,
    this.createdAt,
    this.updatedAt,
    this.vehicleType,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        name: json["name"],
        registrationNumber: json["registration_number"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        vehicleType: json["vehicle_type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "registration_number": registrationNumber,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "vehicle_type": vehicleType,
      };
}
