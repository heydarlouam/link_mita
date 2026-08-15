import 'package:equatable/equatable.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'appointment_domain.dart';

class AppointmentStateModel extends Equatable {
  final bool loading;
  final bool loadingAppointments;
  final String? error;
  final List<WorkingHour> workingHours;
  final List<Appointment> appointments;
  final List<TimeSlot> timeSlots;
  final List<int> activeDays;
  final Jalali selectedDate;
  final TimeSlot? selectedSlot;
  final bool showForm;
  final bool isSubmitting;

  // Form fields
  final String name;
  final String phone;
  final bool isNameValid;
  final bool isPhoneValid;
  final String nameValidationMessage;
  final String phoneValidationMessage;

  const AppointmentStateModel({
    this.loading = true,
    this.loadingAppointments = true,
    this.error,
    this.workingHours = const [],
    this.appointments = const [],
    this.timeSlots = const [],
    this.activeDays = const [],
    required this.selectedDate,
    this.selectedSlot,
    this.showForm = false,
    this.isSubmitting = false,
    this.name = '',
    this.phone = '',
    this.isNameValid = false,
    this.isPhoneValid = false,
    this.nameValidationMessage = '',
    this.phoneValidationMessage = '',
  });

  AppointmentStateModel copyWith({
    bool? loading,
    bool? loadingAppointments,
    String? error,
    List<WorkingHour>? workingHours,
    List<Appointment>? appointments,
    List<TimeSlot>? timeSlots,
    List<int>? activeDays,
    Jalali? selectedDate,
    TimeSlot? selectedSlot,
    bool? showForm,
    bool? isSubmitting,
    String? name,
    String? phone,
    bool? isNameValid,
    bool? isPhoneValid,
    String? nameValidationMessage,
    String? phoneValidationMessage,
  }) {
    return AppointmentStateModel(
      loading: loading ?? this.loading,
      loadingAppointments: loadingAppointments ?? this.loadingAppointments,
      error: error ?? this.error,
      workingHours: workingHours ?? this.workingHours,
      appointments: appointments ?? this.appointments,
      timeSlots: timeSlots ?? this.timeSlots,
      activeDays: activeDays ?? this.activeDays,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: selectedSlot ?? this.selectedSlot,
      showForm: showForm ?? this.showForm,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isNameValid: isNameValid ?? this.isNameValid,
      isPhoneValid: isPhoneValid ?? this.isPhoneValid,
      nameValidationMessage: nameValidationMessage ?? this.nameValidationMessage,
      phoneValidationMessage: phoneValidationMessage ?? this.phoneValidationMessage,
    );
  }

  bool get isWorkingDay {
    if (activeDays.isEmpty) return false;
    return activeDays.contains(selectedDate.weekDay);
  }

  bool get isHoliday => !isWorkingDay;

  List<SlotUI> get slotUIList {
    return timeSlots.map((slot) {
      final isSelected = selectedSlot != null && selectedSlot!.startTime == slot.startTime;
      return SlotUI.fromTimeSlot(slot, isSelected: isSelected);
    }).toList();
  }

  String getPersianDateString(Jalali date) {
    const monthNames = [
      'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
      'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
    ];
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  bool get isFormValid => isNameValid && isPhoneValid;

  @override
  List<Object?> get props => [
    loading,
    loadingAppointments,
    error,
    workingHours,
    appointments,
    timeSlots,
    activeDays,
    selectedDate,
    selectedSlot,
    showForm,
    isSubmitting,
    name,
    phone,
    isNameValid,
    isPhoneValid,
    nameValidationMessage,
    phoneValidationMessage,
  ];
}