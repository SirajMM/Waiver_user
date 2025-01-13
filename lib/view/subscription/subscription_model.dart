// To parse this JSON data, do
//
//     final subcriptionTypes = subcriptionTypesFromJson(jsonString);

import 'dart:convert';

SubscriptionTypes subscriptionTypesFromJson(String str) =>
    SubscriptionTypes.fromJson(json.decode(str));

String subscriptionTypesToJson(SubscriptionTypes data) =>
    json.encode(data.toJson());

class SubscriptionTypes {
  int? status;
  String? message;
  List<SubscriptionTypeData>? data;

  SubscriptionTypes({
    this.status,
    this.message,
    this.data,
  });

  factory SubscriptionTypes.fromJson(Map<String, dynamic> json) =>
      SubscriptionTypes(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<SubscriptionTypeData>.from(
                json["data"]!.map((x) => SubscriptionTypeData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class SubscriptionTypeData {
  int? id;
  String? name;

  SubscriptionTypeData({
    this.id,
    this.name,
  });

  factory SubscriptionTypeData.fromJson(Map<String, dynamic> json) =>
      SubscriptionTypeData(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}
