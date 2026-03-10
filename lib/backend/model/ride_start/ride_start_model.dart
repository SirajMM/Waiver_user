import 'dart:convert';

class Tip {
  String amount;

  Tip({
    required this.amount,
  });
}
// To parse this JSON data, do
//
//     final ridePaymentresponseModel = ridePaymentresponseModelFromJson(jsonString);

RidePaymentresponseModel ridePaymentresponseModelFromJson(String str) =>
    RidePaymentresponseModel.fromJson(json.decode(str));

String ridePaymentresponseModelToJson(RidePaymentresponseModel data) => json.encode(data.toJson());

class RidePaymentresponseModel {
  int? status;
  String? message;
  RidePaymentData? data;

  RidePaymentresponseModel({
    this.status,
    this.message,
    this.data,
  });

  factory RidePaymentresponseModel.fromJson(Map<String, dynamic> json) => RidePaymentresponseModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null ? null : RidePaymentData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class RidePaymentData {
  String? fare;
  String? tip;
  String? promo;
  String? tax;
  String? total;
  String? referralDiscount;
  String? ride;
  String? razorpayOrderId;
  String? paymentType;

  RidePaymentData(
      {this.fare,
      this.tip,
      this.promo,
      this.tax,
      this.total,
      this.referralDiscount,
      this.ride,
      this.razorpayOrderId,
      this.paymentType});

  factory RidePaymentData.fromJson(Map<String, dynamic> json) => RidePaymentData(
        fare: json["fare"],
        tip: json["tip"],
        promo: json["promo"],
        tax: json["tax"],
        total: json["total"],
        ride: json["ride"],
        referralDiscount: json["referral_discount"],
        razorpayOrderId: json["razorpay_order_id"],
        paymentType: json["payment_type"],
      );

  Map<String, dynamic> toJson() => {
        "fare": fare,
        "tip": tip,
        "promo": promo,
        "tax": tax,
        "total": total,
        "ride": ride,
        "referral_discount": referralDiscount,
        "razorpay_order_id": razorpayOrderId,
        "payment_type": paymentType
      };
}
