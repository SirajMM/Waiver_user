// To parse this JSON data, do
//
//     final tripCancelResponseModel = tripCancelResponseModelFromJson(jsonString);

import 'dart:convert';

TripCancelResponseModel tripCancelResponseModelFromJson(String str) =>
    TripCancelResponseModel.fromJson(json.decode(str));

String tripCancelResponseModelToJson(TripCancelResponseModel data) =>
    json.encode(data.toJson());

class TripCancelResponseModel {
  int? status;
  String? message;
  List<TripCancelData>? data;

  TripCancelResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory TripCancelResponseModel.fromJson(Map<String, dynamic> json) =>
      TripCancelResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<TripCancelData>.from(
                json["data"]!.map((x) => TripCancelData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class TripCancelData {
  int? id;
  String? reason;
  bool? isUser;
  DateTime? createdAt;
  DateTime? updatedAt;

  TripCancelData({
    this.id,
    this.reason,
    this.isUser,
    this.createdAt,
    this.updatedAt,
  });

  factory TripCancelData.fromJson(Map<String, dynamic> json) => TripCancelData(
        id: json["id"],
        reason: json["reason"],
        isUser: json["is_user"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "reason": reason,
        "is_user": isUser,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
      };
}
