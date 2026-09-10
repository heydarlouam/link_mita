// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentModel _$AppointmentModelFromJson(Map<String, dynamic> json) =>
    AppointmentModel(
          id: json[r'$id'] as String?,
          profileId: json['profiles_id'] as String?,
          userFullname: json['user_fullname'] as String?,
          userPhone: json['user_phone'] as String?,
          appointmentDateOnly: json['appointment_date_only'] as String?,
          appointmentTimeStart: json['appointment_time_start'] as String?,
          appointmentTimeEnd: json['appointment_time_end'] as String?,
          serviceDuration: (json['service_duration'] as num?)?.toInt(),
          status: json['status'] as String?,  // ✅ تغییر به String
          createdAt: json['createdAt'] as String?,
          updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$AppointmentModelToJson(AppointmentModel instance) =>
    <String, dynamic>{
          r'$id': instance.id,
          'profiles_id': instance.profileId,
          'user_fullname': instance.userFullname,
          'user_phone': instance.userPhone,
          'appointment_date_only': instance.appointmentDateOnly,
          'appointment_time_start': instance.appointmentTimeStart,
          'appointment_time_end': instance.appointmentTimeEnd,
          'service_duration': instance.serviceDuration,
          'status': instance.status,
          'createdAt': instance.createdAt,
          'updatedAt': instance.updatedAt,
    };