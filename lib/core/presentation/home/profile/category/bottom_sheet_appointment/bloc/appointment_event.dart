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
  const LoadMoreSearchResults({required this.profileId, required this.phone});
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
  const SearchAppointments({required this.profileId, required this.phone});
  @override
  List<Object?> get props => [profileId, phone];
}

class ClearSearchResults extends AppointmentEvent {}

// ===== RESET =====
class ResetError extends AppointmentEvent {}

class ResetSuccess extends AppointmentEvent {}
