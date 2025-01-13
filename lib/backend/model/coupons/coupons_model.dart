// To parse this JSON data, do
//
//     final couponResponseModel = couponResponseModelFromJson(jsonString);

import 'dart:convert';

CouponResponseModel couponResponseModelFromJson(String str) =>
    CouponResponseModel.fromJson(json.decode(str));

String couponResponseModelToJson(CouponResponseModel data) =>
    json.encode(data.toJson());

class CouponResponseModel {
  int? status;
  String? message;
  List<CouponData>? data;

  CouponResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory CouponResponseModel.fromJson(Map<String, dynamic> json) =>
      CouponResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<CouponData>.from(
                json["data"]!.map((x) => CouponData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class CouponData {
  String? id;
  String? title;
  String? content;
  DateTime? sendTime;
  DateTime? expireTime;
  String? couponType;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? user;

  CouponData({
    this.id,
    this.title,
    this.content,
    this.sendTime,
    this.expireTime,
    this.couponType,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory CouponData.fromJson(Map<String, dynamic> json) => CouponData(
        id: json["id"],
        title: json["title"],
        content: json["content"],
        sendTime: json["send_time"] == null
            ? null
            : DateTime.parse(json["send_time"]),
        expireTime: json["expire_time"] == null
            ? null
            : DateTime.parse(json["expire_time"]),
        couponType: json["coupon_type"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "content": content,
        "send_time": sendTime?.toIso8601String(),
        "expire_time": expireTime?.toIso8601String(),
        "coupon_type": couponType,
        "created_at":
            "${createdAt!.year.toString().padLeft(4, '0')}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}",
        "updated_at":
            "${updatedAt!.year.toString().padLeft(4, '0')}-${updatedAt!.month.toString().padLeft(2, '0')}-${updatedAt!.day.toString().padLeft(2, '0')}",
        "user": user,
      };
}
