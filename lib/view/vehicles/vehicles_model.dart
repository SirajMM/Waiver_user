// To parse this JSON data, do
//
//     final removeVehicleResponseModel = removeVehicleResponseModelFromJson(jsonString);

import 'dart:convert';

RemoveVehicleResponseModel removeVehicleResponseModelFromJson(String str) =>
    RemoveVehicleResponseModel.fromJson(json.decode(str));

String removeVehicleResponseModelToJson(RemoveVehicleResponseModel data) =>
    json.encode(data.toJson());

class RemoveVehicleResponseModel {
  int? status;
  String? message;
  Data? data;

  RemoveVehicleResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory RemoveVehicleResponseModel.fromJson(Map<String, dynamic> json) =>
      RemoveVehicleResponseModel(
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
  Data();

  factory Data.fromJson(Map<String, dynamic> json) => Data();

  Map<String, dynamic> toJson() => {};
}

GetTransmissionTypeResponseModel getTransmissionTypeResponseModelFromJson(
        String str) =>
    GetTransmissionTypeResponseModel.fromJson(json.decode(str));

String getTransmissionTypeResponseModelToJson(
        GetTransmissionTypeResponseModel data) =>
    json.encode(data.toJson());

class GetTransmissionTypeResponseModel {
  int? status;
  String? message;
  List<Transmission>? data;

  GetTransmissionTypeResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory GetTransmissionTypeResponseModel.fromJson(
          Map<String, dynamic> json) =>
      GetTransmissionTypeResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Transmission>.from(
                json["data"]!.map((x) => Transmission.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Transmission {
  int? id;
  String? name;

  Transmission({
    this.id,
    this.name,
  });

  factory Transmission.fromJson(Map<String, dynamic> json) => Transmission(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}
