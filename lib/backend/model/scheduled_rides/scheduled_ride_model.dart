import 'dart:convert';

import 'package:get/get.dart';

class ScheduledRideModel {
  final int? status;
  final String? message;
  final List<ScheduledRideData>? data;

  ScheduledRideModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ScheduledRideModel.fromJson(Map<String, dynamic> json) {
    return ScheduledRideModel(
      status: json['status'] as int?,
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) =>
              ScheduledRideData.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'data': data?.map((e) => e.toJson()).toList(),
      };
}

ScheduledRideModel scheduledRideModelFromJson(String str) =>
    ScheduledRideModel.fromJson(json.decode(str));

class ScheduledRideData {
  final String? id;
  final String? driver;
  final String? passenger;
  final String? startLocation;
  final String? endLocation;
  final String? startLocationLat;
  final String? startLocationLong;
  final String? endLocationLat;
  final String? endLocationLong;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? duration;
  final String? distance;
  final String? returnDistance;
  final String? rideStatus;
  final String? amount;
  final bool? isPaid;
  final DateTime? paidTime;
  final DateTime? created;
  final dynamic userVehicle;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final RxBool isLoading;

  ScheduledRideData({
    required this.id,
    required this.driver,
    required this.passenger,
    required this.startLocation,
    required this.endLocation,
    required this.startLocationLat,
    required this.startLocationLong,
    required this.endLocationLat,
    required this.endLocationLong,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.distance,
    required this.returnDistance,
    required this.rideStatus,
    required this.amount,
    required this.isPaid,
    required this.paidTime,
    required this.created,
    required this.userVehicle,
    required this.createdAt,
    required this.updatedAt,
    required this.isLoading,
  });

  factory ScheduledRideData.fromJson(Map<String, dynamic> json) {
    return ScheduledRideData(
        id: json['id'] as String?,
        driver: json['driver'] as String?,
        passenger: json['passenger'] as String?,
        startLocation: json['start_location'] as String?,
        endLocation: json['end_location'] as String?,
        startLocationLat: json['start_location_lat'] as String?,
        startLocationLong: json['start_location_long'] as String?,
        endLocationLat: json['end_location_lat'] as String?,
        endLocationLong: json['end_location_long'] as String?,
        startTime: json['start_time'] != null
            ? DateTime.tryParse(json['start_time'])
            : null,
        endTime: json['end_time'] != null
            ? DateTime.tryParse(json['end_time'])
            : null,
        duration: json['duration'] as int?,
        distance: json['distance'] as String?,
        returnDistance: json['return_distance'] as String?,
        rideStatus: json['ride_status'] as String?,
        amount: json['amount'] as String?,
        isPaid: json['is_paid'] as bool?,
        paidTime: json['paid_time'] != null
            ? DateTime.tryParse(json['paid_time'])
            : null,
        created:
            json['created'] != null ? DateTime.tryParse(json['created']) : null,
        userVehicle: json['user_vehicle'],
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'])
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'])
            : null,
        isLoading: RxBool(false));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'driver': driver,
        'passenger': passenger,
        'start_location': startLocation,
        'end_location': endLocation,
        'start_location_lat': startLocationLat,
        'start_location_long': startLocationLong,
        'end_location_lat': endLocationLat,
        'end_location_long': endLocationLong,
        'start_time': startTime?.toIso8601String(),
        'end_time': endTime?.toIso8601String(),
        'duration': duration,
        'distance': distance,
        'return_distance': returnDistance,
        'ride_status': rideStatus,
        'amount': amount,
        'is_paid': isPaid,
        'paid_time': paidTime?.toIso8601String(),
        'created': created?.toIso8601String(),
        'user_vehicle': userVehicle,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };
}
