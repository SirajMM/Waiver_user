// To parse this JSON data, do
//
//     final setupAccountResponseModel = setupAccountResponseModelFromJson(jsonString);

import 'dart:convert';

class GenderModel {
  String label;
  String code;
  GenderModel({required this.label, required this.code});
}

SetupAccountResponseModel setupAccountResponseModelFromJson(String str) =>
    SetupAccountResponseModel.fromJson(json.decode(str));

String setupAccountResponseModelToJson(SetupAccountResponseModel data) =>
    json.encode(data.toJson());

class SetupAccountResponseModel {
  int? status;
  String? message;
  SetupAccountData? data;

  SetupAccountResponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory SetupAccountResponseModel.fromJson(Map<String, dynamic> json) =>
      SetupAccountResponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : SetupAccountData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class SetupAccountData {
  String? fullname;
  String? email;
  String? referralCode;

  SetupAccountData({
    this.fullname,
    this.email,
    this.referralCode,
  });

  factory SetupAccountData.fromJson(Map<String, dynamic> json) =>
      SetupAccountData(
        fullname: json["fullname"],
        email: json["email"],
        referralCode: json["referral_code"],
      );

  Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "email": email,
        "referral_code": referralCode,
      };
}
