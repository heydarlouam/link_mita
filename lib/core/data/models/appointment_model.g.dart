// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentModel _$AppointmentModelFromJson(Map<String, dynamic> json) =>
    AppointmentModel(
      $id: json[r'$id'] as String?,
      profile_id: json['profile_id'] as String?,
      user_fullname: json['user_fullname'] as String?,
      user_phone: json['user_phone'] as String?,
      appointment_date: json['appointment_date'] as String?,
      appointment_date_only: json['appointment_date_only'] as String?,
      appointment_time: json['appointment_time'] as String?,
      status:
          (json['status'] as List<dynamic>?)?.map((e) => e as String).toList(),
      $createdAt: json[r'$createdAt'] as String?,
      $updatedAt: json[r'$updatedAt'] as String?,
    );

Map<String, dynamic> _$AppointmentModelToJson(AppointmentModel instance) =>
    <String, dynamic>{
      r'$id': instance.$id,
      'profile_id': instance.profile_id,
      'user_fullname': instance.user_fullname,
      'user_phone': instance.user_phone,
      'appointment_date': instance.appointment_date,
      'appointment_date_only': instance.appointment_date_only,
      'appointment_time': instance.appointment_time,
      'status': instance.status,
      r'$createdAt': instance.$createdAt,
      r'$updatedAt': instance.$updatedAt,
    };

AvailableSlotsResponse _$AvailableSlotsResponseFromJson(
        Map<String, dynamic> json) =>
    AvailableSlotsResponse(
      availableSlots: (json['availableSlots'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      bookedSlots: (json['bookedSlots'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      allSlots:
          (json['allSlots'] as List<dynamic>).map((e) => e as String).toList(),
      workStart: json['workStart'] as String,
      workEnd: json['workEnd'] as String,
      slotDuration: (json['slotDuration'] as num).toInt(),
      profile: json['profile'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$AvailableSlotsResponseToJson(
        AvailableSlotsResponse instance) =>
    <String, dynamic>{
      'availableSlots': instance.availableSlots,
      'bookedSlots': instance.bookedSlots,
      'allSlots': instance.allSlots,
      'workStart': instance.workStart,
      'workEnd': instance.workEnd,
      'slotDuration': instance.slotDuration,
      'profile': instance.profile,
    };

CreateAppointmentResponse _$CreateAppointmentResponseFromJson(
        Map<String, dynamic> json) =>
    CreateAppointmentResponse(
      success: json['success'] as bool,
      appointment: json['appointment'] as Map<String, dynamic>?,
      error: json['error'] as String?,
    );

Map<String, dynamic> _$CreateAppointmentResponseToJson(
        CreateAppointmentResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'appointment': instance.appointment,
      'error': instance.error,
    };
