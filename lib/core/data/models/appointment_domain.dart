import 'appointment_models.dart';
import 'working_hour_model.dart';

import 'appointment_models.dart';
import 'working_hour_model.dart';
// lib/core/data/models/appointment_domain.dart
class Appointment {
  final String id;
  final String profileId;
  final String userFullname;
  final String userPhone;
  final String appointmentDateOnly;
  final String appointmentTimeStart;
  final String appointmentTimeEnd;
  final int serviceDuration;
  final String? status;  // ✅ تغییر به String? به جای List<String>
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    required this.id,
    required this.profileId,
    required this.userFullname,
    required this.userPhone,
    required this.appointmentDateOnly,
    required this.appointmentTimeStart,
    required this.appointmentTimeEnd,
    required this.serviceDuration,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Appointment.fromModel(AppointmentModel model) {
    return Appointment(
      id: model.id ?? '',
      profileId: model.profileId ?? '',
      userFullname: model.userFullname ?? 'ناشناس',
      userPhone: model.userPhone ?? '',
      appointmentDateOnly: model.appointmentDateOnly ?? '',
      appointmentTimeStart: model.appointmentTimeStart ?? '',
      appointmentTimeEnd: model.appointmentTimeEnd ?? '',
      serviceDuration: model.serviceDuration ?? 25,
      status: model.status,  // ✅ مستقیم استفاده می‌کنیم
      createdAt: model.createdAt != null
          ? DateTime.tryParse(model.createdAt!) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: model.updatedAt != null
          ? DateTime.tryParse(model.updatedAt!) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  AppointmentModel toModel() {
    return AppointmentModel(
      id: id,
      profileId: profileId,
      userFullname: userFullname,
      userPhone: userPhone,
      appointmentDateOnly: appointmentDateOnly,
      appointmentTimeStart: appointmentTimeStart,
      appointmentTimeEnd: appointmentTimeEnd,
      serviceDuration: serviceDuration,
      status: status,
      createdAt: createdAt.toIso8601String(),
      updatedAt: updatedAt.toIso8601String(),
    );
  }

  bool get isRegistered {
    return status?.toLowerCase() == 'registered';
  }
}

// ============================================================
// WORKING HOUR (DOMAIN)
// ============================================================

class WorkingHour {
  final String id;
  final String profileId;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final int isActive;
  final String? lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  WorkingHour({
    required this.id,
    required this.profileId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isActive,
    this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
  });

  factory WorkingHour.fromModel(WorkingHourModel model) {
    return WorkingHour(
      id: model.id ?? '',
      profileId: model.profileId ?? '',
      dayOfWeek: model.dayOfWeek,
      startTime: model.startTime,
      endTime: model.endTime,
      isActive: model.isActive,
      lunchBreak: model.lunchBreak,
      breakDuration: model.breakDuration,
      slotDuration: model.slotDuration,
      slotGap: model.slotGap,
      breakAfterSlots: model.breakAfterSlots,
    );
  }

  WorkingHourModel toModel() {
    return WorkingHourModel(
      id: id,
      profileId: profileId,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      isActive: isActive,
      lunchBreak: lunchBreak,
      breakDuration: breakDuration,
      slotDuration: slotDuration,
      slotGap: slotGap,
      breakAfterSlots: breakAfterSlots,
    );
  }

  (String start, String end)? getLunchBreakTimes() {
    if (lunchBreak == null || lunchBreak!.isEmpty) return null;
    final parts = lunchBreak!.split('-');
    if (parts.length != 2) return null;
    return (parts[0].trim(), parts[1].trim());
  }
}

// ============================================================
// SLOT STATE
// ============================================================

enum SlotState { available, occupied, past, lunch, selected }

// ============================================================
// TIME SLOT
// ============================================================

class TimeSlot {
  final String startTime;
  final String endTime;
  final int duration;
  final SlotState state;
  final Appointment? appointment;

  const TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.duration,
    this.state = SlotState.available,
    this.appointment,
  });

  TimeSlot copyWith({
    String? startTime,
    String? endTime,
    int? duration,
    SlotState? state,
    Appointment? appointment,
  }) {
    return TimeSlot(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      state: state ?? this.state,
      appointment: appointment ?? this.appointment,
    );
  }
}

// ============================================================
// SLOT UI
// ============================================================

class SlotUI {
  final String startTime;
  final String endTime;
  final bool isOccupied;
  final bool isPast;
  final bool isLunch;
  final bool isSelected;
  final String? appointmentUser;

  const SlotUI({
    required this.startTime,
    required this.endTime,
    this.isOccupied = false,
    this.isPast = false,
    this.isLunch = false,
    this.isSelected = false,
    this.appointmentUser,
  });

  factory SlotUI.fromTimeSlot(TimeSlot slot, {bool isSelected = false}) {
    return SlotUI(
      startTime: slot.startTime,
      endTime: slot.endTime,
      isOccupied: slot.state == SlotState.occupied,
      isPast: slot.state == SlotState.past,
      isLunch: slot.state == SlotState.lunch,
      isSelected: isSelected,
      appointmentUser: slot.appointment?.userFullname,
    );
  }

  bool get isDisabled => isOccupied || isPast || isLunch;

  String get statusText {
    if (isPast) return 'گذشته';
    if (isOccupied) return 'رزرو شده';
    if (isLunch) return 'ناهار';
    return 'قابل رزرو';
  }
}
