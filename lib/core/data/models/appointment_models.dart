import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';


part 'appointment_models.g.dart';

@JsonSerializable()
class AppointmentModel extends Equatable {
  @JsonKey(name: 'id')  // ⬅️ تغییر از '\$id' به 'id'
  final String? id;

  @JsonKey(name: 'profiles_id')  // ⬅️ تغییر از 'profile_id' به 'profiles_id'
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
  final List<String>? status;

  @JsonKey(name: 'created_at')  // ⬅️ تغییر از '\$createdAt' به 'created_at'
  final String? createdAt;

  @JsonKey(name: 'updated_at')  // ⬅️ تغییر (اختیاری)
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

  // ⬇️ این متد رو تغییر بده
  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    // تبدیل status از string به list
    if (json['status'] is String) {
      json['status'] = [json['status']];
    }
    // اگه status null بود، یه لیست خالی بذار
    json['status'] ??= <String>[];

    return _$AppointmentModelFromJson(json);
  }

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

// @JsonSerializable()
// class AppointmentModel extends Equatable {
//   @JsonKey(name: '\$id')
//   final String? id;
//
//   @JsonKey(name: 'profile_id')
//   final String? profileId;
//
//   @JsonKey(name: 'user_fullname')
//   final String? userFullname;
//
//   @JsonKey(name: 'user_phone')
//   final String? userPhone;
//
//   @JsonKey(name: 'appointment_date_only')
//   final String? appointmentDateOnly;
//
//   @JsonKey(name: 'appointment_time_start')
//   final String? appointmentTimeStart;
//
//   @JsonKey(name: 'appointment_time_end')
//   final String? appointmentTimeEnd;
//
//   @JsonKey(name: 'service_duration')
//   final int? serviceDuration;
//
//   @JsonKey(name: 'status')
//   final List<String>? status;
//
//   @JsonKey(name: '\$createdAt')
//   final String? createdAt;
//
//   @JsonKey(name: '\$updatedAt')
//   final String? updatedAt;
//
//   const AppointmentModel({
//     this.id,
//     this.profileId,
//     this.userFullname,
//     this.userPhone,
//     this.appointmentDateOnly,
//     this.appointmentTimeStart,
//     this.appointmentTimeEnd,
//     this.serviceDuration,
//     this.status,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
//       _$AppointmentModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$AppointmentModelToJson(this);
//
//   @override
//   List<Object?> get props => [
//     id,
//     profileId,
//     userFullname,
//     userPhone,
//     appointmentDateOnly,
//     appointmentTimeStart,
//     appointmentTimeEnd,
//     serviceDuration,
//     status,
//     createdAt,
//     updatedAt,
//   ];
// }