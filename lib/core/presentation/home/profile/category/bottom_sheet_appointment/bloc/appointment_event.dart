// // lib/core/presentation/home/bloc/appointment_event.dart
// import 'package:equatable/equatable.dart';
//
//
//
// abstract class AppointmentEvent extends Equatable {
//   const AppointmentEvent();
//   @override
//   List<Object?> get props => [];
// }
//
// class AppointmentStarted extends AppointmentEvent {
//   final String profileId;
//   const AppointmentStarted({required this.profileId});
//   @override
//   List<Object?> get props => [profileId];
// }
//
// class ResetError extends AppointmentEvent {}
// class ResetSuccess extends AppointmentEvent {}
//
// class LoadAvailableSlots extends AppointmentEvent {
//   final String profileId;
//   final DateTime date;
//   const LoadAvailableSlots({required this.profileId, required this.date});
//   @override
//   List<Object?> get props => [profileId, date];
// }
//
// class LoadMonthlyAppointments extends AppointmentEvent {
//   final String profileId;
//   final DateTime month;
//   const LoadMonthlyAppointments({required this.profileId, required this.month});
//   @override
//   List<Object?> get props => [profileId, month];
// }
//
// class SelectDate extends AppointmentEvent {
//   final DateTime date;
//   final String profileId;
//   const SelectDate(this.date, {required this.profileId});
//   @override
//   List<Object?> get props => [date, profileId];
// }
//
// class SelectTime extends AppointmentEvent {
//   final String time;
//   const SelectTime(this.time);
//   @override
//   List<Object?> get props => [time];
// }
//
// class ChangeMonth extends AppointmentEvent {
//   final int offset;
//   final String profileId;
//   const ChangeMonth({required this.offset, required this.profileId});
//   @override
//   List<Object?> get props => [offset, profileId];
// }
//
// class SubmitReservation extends AppointmentEvent {
//   final String profileId;
//   final String fullname;
//   final String phone;
//   final String date;
//   final String time;
//   const SubmitReservation({
//     required this.profileId,
//     required this.fullname,
//     required this.phone,
//     required this.date,
//     required this.time,
//   });
//   @override
//   List<Object?> get props => [profileId, fullname, phone, date, time];
// }
//
// class OpenForm extends AppointmentEvent {}
// class CloseForm extends AppointmentEvent {}
//
// // ✅ اضافه کردن Event جستجو
// class SearchAppointments extends AppointmentEvent {
//   final String profileId;
//   final String phone;
//   const SearchAppointments({
//     required this.profileId,
//     required this.phone,
//   });
//   @override
//   List<Object?> get props => [profileId, phone];
// }
//
// // ✅ اضافه کردن Event برای Clear Search Results
// class ClearSearchResults extends AppointmentEvent {}
//
// // lib/core/presentation/home/bloc/appointment_event.dart
//
// // ===== Event‌های جدید برای مدیریت فرم و اعتبارسنجی =====
//
// class ValidateFormFields extends AppointmentEvent {
//   final String fullname;
//   final String phone;
//   const ValidateFormFields({
//     required this.fullname,
//     required this.phone,
//   });
//   @override
//   List<Object?> get props => [fullname, phone];
// }
//
// class ClearFormErrors extends AppointmentEvent {}
//
// class UpdateFullname extends AppointmentEvent {
//   final String fullname;
//   const UpdateFullname(this.fullname);
//   @override
//   List<Object?> get props => [fullname];
// }
//
// class UpdatePhone extends AppointmentEvent {
//   final String phone;
//   const UpdatePhone(this.phone);
//   @override
//   List<Object?> get props => [phone];
// }
//
// class ResetForm extends AppointmentEvent {}

import 'package:equatable/equatable.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../../../../../../data/models/appointment_domain.dart';

abstract class AppointmentEvent extends Equatable {
  const AppointmentEvent();
  @override
  List<Object?> get props => [];
}
class LoadMoreSearchResults extends AppointmentEvent {
  final String profileId;
  final String phone;
  const LoadMoreSearchResults({
    required this.profileId,
    required this.phone,
  });
  @override
  List<Object?> get props => [profileId, phone];
}
// ===== LOAD DATA =====
class LoadInitialData extends AppointmentEvent {
  final String profileId;
  const LoadInitialData({required this.profileId});
  @override
  List<Object?> get props => [profileId];
}

// ===== SELECT DATE =====
class SelectDate extends AppointmentEvent {
  final Jalali date;
  final String profileId;
  const SelectDate({required this.date, required this.profileId});
  @override
  List<Object?> get props => [date, profileId];
}

// ===== SELECT SLOT =====
class SelectSlot extends AppointmentEvent {
  final TimeSlot slot;
  const SelectSlot({required this.slot});
  @override
  List<Object?> get props => [slot];
}

// ===== FORM =====
class ToggleForm extends AppointmentEvent {}
class CloseForm extends AppointmentEvent {}
class ClearForm extends AppointmentEvent {}

// ===== UPDATE FORM FIELDS =====
class UpdateName extends AppointmentEvent {
  final String name;
  const UpdateName({required this.name});
  @override
  List<Object?> get props => [name];
}

class UpdatePhone extends AppointmentEvent {
  final String phone;
  const UpdatePhone({required this.phone});
  @override
  List<Object?> get props => [phone];
}

// ===== SUBMIT =====
class SubmitReservation extends AppointmentEvent {
  final String profileId;
  final String name;
  final String phone;
  const SubmitReservation({
    required this.profileId,
    required this.name,
    required this.phone,
  });
  @override
  List<Object?> get props => [profileId, name, phone];
}

// ===== SEARCH =====
class SearchAppointments extends AppointmentEvent {
  final String profileId;
  final String phone;
  const SearchAppointments({
    required this.profileId,
    required this.phone,
  });
  @override
  List<Object?> get props => [profileId, phone];
}

class ClearSearchResults extends AppointmentEvent {}

// ===== RESET =====
class ResetError extends AppointmentEvent {}
class ResetSuccess extends AppointmentEvent {}