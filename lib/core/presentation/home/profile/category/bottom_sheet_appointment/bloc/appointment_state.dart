import 'package:equatable/equatable.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../../../../../../data/models/appointment_domain.dart';

class AppointmentState extends Equatable {
  final bool isLoadingMore; // ⬅️ جدید
  final bool hasMore; // ⬅️ جدید
  final int currentOffset; // ⬅️ جدید
  final String currentPhone; // ⬅️ جدید (برای LoadMore)

  // Loading states
  final bool loading;
  final bool loadingAppointments;
  final bool isSearching;
  final bool isSubmitting;

  // Error & Success
  final String? error;
  final String? successMessage;

  // Working hours
  final List<WorkingHour> workingHours;
  final List<int> activeDays;

  // Appointments
  final List<Appointment> appointments;
  final List<TimeSlot> timeSlots;
  final List<Appointment> searchResults;

  // Selection
  final Jalali selectedDate;
  final TimeSlot? selectedSlot;
  final bool showForm;

  // Form fields
  final String name;
  final String phone;
  final bool isNameValid;
  final bool isPhoneValid;
  final String nameValidationMessage;
  final String phoneValidationMessage;

  // Search state
  final bool hasSearched;

  const AppointmentState({
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentOffset = 0,
    this.currentPhone = '',
    this.loading = true,
    this.loadingAppointments = true,
    this.isSearching = false,
    this.isSubmitting = false,
    this.error,
    this.successMessage,
    this.workingHours = const [],
    this.activeDays = const [],
    this.appointments = const [],
    this.timeSlots = const [],
    this.searchResults = const [],
    required this.selectedDate,
    this.selectedSlot,
    this.showForm = false,
    this.name = '',
    this.phone = '',
    this.isNameValid = false,
    this.isPhoneValid = false,
    this.nameValidationMessage = '',
    this.phoneValidationMessage = '',
    this.hasSearched = false,
  });

  AppointmentState copyWith({
    bool? isLoadingMore,
    bool? hasMore,
    int? currentOffset,
    String? currentPhone,
    bool? loading,
    bool? loadingAppointments,
    bool? isSearching,
    bool? isSubmitting,
    String? error,
    String? successMessage,
    List<WorkingHour>? workingHours,
    List<int>? activeDays,
    List<Appointment>? appointments,
    List<TimeSlot>? timeSlots,
    List<Appointment>? searchResults,
    Jalali? selectedDate,
    TimeSlot? selectedSlot,
    bool? showForm,
    String? name,
    String? phone,
    bool? isNameValid,
    bool? isPhoneValid,
    String? nameValidationMessage,
    String? phoneValidationMessage,
    bool? hasSearched,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AppointmentState(
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentOffset: currentOffset ?? this.currentOffset,
      currentPhone: currentPhone ?? this.currentPhone,
      loading: loading ?? this.loading,
      loadingAppointments: loadingAppointments ?? this.loadingAppointments,
      isSearching: isSearching ?? this.isSearching,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : error ?? this.error,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
      workingHours: workingHours ?? this.workingHours,
      activeDays: activeDays ?? this.activeDays,
      appointments: appointments ?? this.appointments,
      timeSlots: timeSlots ?? this.timeSlots,
      searchResults: searchResults ?? this.searchResults,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: selectedSlot ?? this.selectedSlot,
      showForm: showForm ?? this.showForm,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      isNameValid: isNameValid ?? this.isNameValid,
      isPhoneValid: isPhoneValid ?? this.isPhoneValid,
      nameValidationMessage:
          nameValidationMessage ?? this.nameValidationMessage,
      phoneValidationMessage:
          phoneValidationMessage ?? this.phoneValidationMessage,
      hasSearched: hasSearched ?? this.hasSearched,
    );
  }

  bool get isWorkingDay {
    if (activeDays.isEmpty) return false;
    return activeDays.contains(selectedDate.weekDay);
  }

  bool get isHoliday => !isWorkingDay;

  List<SlotUI> get slotUIList {
    return timeSlots.map((slot) {
      final isSelected =
          selectedSlot != null && selectedSlot!.startTime == slot.startTime;
      return SlotUI.fromTimeSlot(slot, isSelected: isSelected);
    }).toList();
  }

  String getPersianDateString(Jalali date) {
    const monthNames = [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  bool get isFormValid => isNameValid && isPhoneValid;

  @override
  List<Object?> get props => [
    loading,
    loadingAppointments,
    isSearching,
    isSubmitting,
    error,
    successMessage,
    workingHours,
    activeDays,
    appointments,
    timeSlots,
    searchResults,
    selectedDate,
    selectedSlot,
    showForm,
    name,
    phone,
    isNameValid,
    isPhoneValid,
    nameValidationMessage,
    phoneValidationMessage,
    hasSearched,
  ];
}
