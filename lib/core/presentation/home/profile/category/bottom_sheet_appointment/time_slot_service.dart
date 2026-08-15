import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:shamsi_date/shamsi_date.dart';


@lazySingleton
class TimeSlotService {
  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  String _minutesToTime(int minutes) {
    final hour = (minutes ~/ 60).toString().padLeft(2, '0');
    final minute = (minutes % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  WorkingHour? getWorkingHourForDay(
      int jalaliWeekDay,
      List<WorkingHour> workingHours,
      ) {
    try {
      return workingHours.firstWhere(
            (wh) => wh.dayOfWeek == jalaliWeekDay && wh.isActive == 1,
      );
    } catch (e) {
      return null;
    }
  }

  List<TimeSlot> generateTimeSlots(WorkingHour wh) {
    final startMin = _timeToMinutes(wh.startTime);
    final endMin = _timeToMinutes(wh.endTime);
    final slotDuration = wh.slotDuration;
    final slotGap = wh.slotGap;
    final breakAfterSlots = wh.breakAfterSlots;
    final breakDuration = wh.breakDuration;

    final lunchBreak = wh.getLunchBreakTimes();
    int? lunchStart;
    int? lunchEnd;
    if (lunchBreak != null) {
      lunchStart = _timeToMinutes(lunchBreak.$1);
      lunchEnd = _timeToMinutes(lunchBreak.$2);
    }

    final List<TimeSlot> slots = [];
    int current = startMin;
    int slotCount = 0;

    while (current + slotDuration <= endMin) {
      if (lunchStart != null && lunchEnd != null) {
        if (current >= lunchStart && current < lunchEnd) {
          current = lunchEnd;
          slotCount = 0;
          continue;
        }
        if (current < lunchStart && current + slotDuration > lunchStart) {
          current = lunchEnd;
          slotCount = 0;
          continue;
        }
      }

      if (slotCount > 0 &&
          breakAfterSlots > 0 &&
          slotCount % breakAfterSlots == 0) {
        current += breakDuration;
        slotCount = 0;
        continue;
      }

      final start = _minutesToTime(current);
      final end = _minutesToTime(current + slotDuration);

      slots.add(
        TimeSlot(
          startTime: start,
          endTime: end,
          duration: slotDuration,
          state: SlotState.available,
        ),
      );

      current += slotDuration + slotGap;
      slotCount++;
    }

    return slots;
  }

  List<TimeSlot> processSlotsWithAppointments({
    required List<TimeSlot> slots,
    required List<Appointment> appointments,
    required bool isToday,
    required int nowMinutes,
  }) {
    return slots.map((slot) {
      final slotStart = _timeToMinutes(slot.startTime);
      final slotEnd = _timeToMinutes(slot.endTime);

      if (isToday && slotEnd <= nowMinutes) {
        return slot.copyWith(state: SlotState.past);
      }

      for (var app in appointments) {
        if (!app.isRegistered) continue;

        final appStart = _timeToMinutes(app.appointmentTimeStart);
        final appEnd = _timeToMinutes(app.appointmentTimeEnd);

        if (slotStart < appEnd && slotEnd > appStart) {
          return slot.copyWith(state: SlotState.occupied, appointment: app);
        }
      }

      return slot;
    }).toList();
  }
}