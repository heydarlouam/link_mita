import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'working_hour_model.g.dart';

// ============================================================
// JsonConverter برای تبدیل String به int
// ============================================================

class StringToIntConverter implements JsonConverter<int, dynamic> {
  const StringToIntConverter();

  @override
  int fromJson(dynamic json) {
    if (json == null) return 0;
    if (json is int) return json;
    if (json is String) return int.tryParse(json) ?? 0;
    return 0;
  }

  @override
  dynamic toJson(int object) => object;
}

// ============================================================
// WorkingHourModel
// ============================================================

@JsonSerializable()
class WorkingHourModel extends Equatable {
  @JsonKey(name: '\$id')
  final String? id;

  @JsonKey(name: 'profile_id')
  final String? profileId;

  @JsonKey(name: 'day_of_week')
  @StringToIntConverter()
  final int dayOfWeek;

  @JsonKey(name: 'start_time')
  final String startTime;

  @JsonKey(name: 'end_time')
  final String endTime;

  @JsonKey(name: 'is_active')
  @StringToIntConverter()
  final int isActive;

  @JsonKey(name: 'lunch_break')
  final String? lunchBreak;

  @JsonKey(name: 'break_duration')
  @StringToIntConverter()
  final int breakDuration;

  @JsonKey(name: 'slot_duration')
  @StringToIntConverter()
  final int slotDuration;

  @JsonKey(name: 'slot_gap')
  @StringToIntConverter()
  final int slotGap;

  @JsonKey(name: 'break_after_slots')
  @StringToIntConverter()
  final int breakAfterSlots;

  @JsonKey(name: '\$createdAt')
  final String? createdAt;

  @JsonKey(name: '\$updatedAt')
  final String? updatedAt;

  const WorkingHourModel({
    this.id,
    this.profileId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isActive,
    this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
    this.createdAt,
    this.updatedAt,
  });

  factory WorkingHourModel.fromJson(Map<String, dynamic> json) =>
      _$WorkingHourModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkingHourModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    profileId,
    dayOfWeek,
    startTime,
    endTime,
    isActive,
    lunchBreak,
    breakDuration,
    slotDuration,
    slotGap,
    breakAfterSlots,
    createdAt,
    updatedAt,
  ];
}