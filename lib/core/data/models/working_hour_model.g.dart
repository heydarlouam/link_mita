// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'working_hour_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkingHourModel _$WorkingHourModelFromJson(Map<String, dynamic> json) =>
    WorkingHourModel(
      id: json['id'] as String?,
      profileId: json['profiles_id'] as String?,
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
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$WorkingHourModelToJson(WorkingHourModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profileId,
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
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
