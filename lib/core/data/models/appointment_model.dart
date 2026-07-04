// lib/core/data/models/appointment_model.dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_model.g.dart';

@JsonSerializable()
class AppointmentModel extends Equatable {
  final String? $id;
  final String? profile_id;
  final String? user_fullname;
  final String? user_phone;
  final String? appointment_date;
  final String? appointment_date_only;
  final String? appointment_time;
  final List<String>? status;
  final String? $createdAt;
  final String? $updatedAt;

  const AppointmentModel({
    this.$id,
    this.profile_id,
    this.user_fullname,
    this.user_phone,
    this.appointment_date,
    this.appointment_date_only,
    this.appointment_time,
    this.status,
    this.$createdAt,
    this.$updatedAt,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      _$AppointmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentModelToJson(this);

  @override
  List<Object?> get props => [
    $id,
    profile_id,
    user_fullname,
    user_phone,
    appointment_date,
    appointment_date_only,
    appointment_time,
    status,
    $createdAt,
    $updatedAt,
  ];
}

@JsonSerializable()
class AvailableSlotsResponse {
  final List<String> availableSlots;
  final List<String> bookedSlots;
  final List<String> allSlots;
  final String workStart;
  final String workEnd;
  final int slotDuration;
  final Map<String, dynamic> profile;

  const AvailableSlotsResponse({
    required this.availableSlots,
    required this.bookedSlots,
    required this.allSlots,
    required this.workStart,
    required this.workEnd,
    required this.slotDuration,
    required this.profile,
  });

  factory AvailableSlotsResponse.fromJson(Map<String, dynamic> json) =>
      _$AvailableSlotsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AvailableSlotsResponseToJson(this);
}

@JsonSerializable()
class CreateAppointmentResponse {
  final bool success;
  final Map<String, dynamic>? appointment;
  final String? error;

  const CreateAppointmentResponse({
    required this.success,
    this.appointment,
    this.error,
  });

  factory CreateAppointmentResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateAppointmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAppointmentResponseToJson(this);
}