// lib/core/data/models/appointment_models.dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_models.g.dart';

@JsonSerializable()
class AppointmentModel extends Equatable {
  @JsonKey(name: '\$id')
  final String? id;

  @JsonKey(name: 'profiles_id')
  final String? profileId;

  @JsonKey(name: 'user_fullname')
  final String? userFullname;

  @JsonKey(name: 'user_phone')
  final String? userPhone;

  @JsonKey(name: 'appointment_date_only')
  final String? appointmentDateOnly;

  @JsonKey(name: 'appointment_time_start')
  final String? appointmentTimeStart;

  @JsonKey(name: 'appointment_time_end')
  final String? appointmentTimeEnd;

  @JsonKey(name: 'service_duration')
  final int? serviceDuration;

  @JsonKey(name: 'status')
  final String? status;  // ✅ تغییر به String

  @JsonKey(name: 'createdAt')
  final String? createdAt;

  @JsonKey(name: 'updatedAt')
  final String? updatedAt;

  const AppointmentModel({
    this.id,
    this.profileId,
    this.userFullname,
    this.userPhone,
    this.appointmentDateOnly,
    this.appointmentTimeStart,
    this.appointmentTimeEnd,
    this.serviceDuration,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      _$AppointmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    profileId,
    userFullname,
    userPhone,
    appointmentDateOnly,
    appointmentTimeStart,
    appointmentTimeEnd,
    serviceDuration,
    status,
    createdAt,
    updatedAt,
  ];
}