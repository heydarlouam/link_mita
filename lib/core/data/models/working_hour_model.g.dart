// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'working_hour_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkingHourModel _$WorkingHourModelFromJson(Map<String, dynamic> json) =>
    WorkingHourModel(
      id: json[r'$id'] as String?,
      profileId: json['profile_id'] as String?,
      dayOfWeek: const StringToIntConverter().fromJson(json['day_of_week']),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      isActive: const StringToIntConverter().fromJson(json['is_active']),
      lunchBreak: json['lunch_break'] as String?,
      breakDuration:
          const StringToIntConverter().fromJson(json['break_duration']),
      slotDuration:
          const StringToIntConverter().fromJson(json['slot_duration']),
      slotGap: const StringToIntConverter().fromJson(json['slot_gap']),
      breakAfterSlots:
          const StringToIntConverter().fromJson(json['break_after_slots']),
      createdAt: json[r'$createdAt'] as String?,
      updatedAt: json[r'$updatedAt'] as String?,
    );

Map<String, dynamic> _$WorkingHourModelToJson(WorkingHourModel instance) =>
    <String, dynamic>{
      r'$id': instance.id,
      'profile_id': instance.profileId,
      'day_of_week': const StringToIntConverter().toJson(instance.dayOfWeek),
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'is_active': const StringToIntConverter().toJson(instance.isActive),
      'lunch_break': instance.lunchBreak,
      'break_duration':
          const StringToIntConverter().toJson(instance.breakDuration),
      'slot_duration':
          const StringToIntConverter().toJson(instance.slotDuration),
      'slot_gap': const StringToIntConverter().toJson(instance.slotGap),
      'break_after_slots':
          const StringToIntConverter().toJson(instance.breakAfterSlots),
      r'$createdAt': instance.createdAt,
      r'$updatedAt': instance.updatedAt,
    };
