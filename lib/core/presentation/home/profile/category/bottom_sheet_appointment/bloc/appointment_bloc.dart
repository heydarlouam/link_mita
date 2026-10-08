import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/data/repositories/appointment_repository.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/time_slot_service.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:injectable/injectable.dart';
import 'appointment_event.dart';
import 'appointment_state.dart';
import 'package:flutter/foundation.dart';

@injectable
class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final AppointmentRepository _repository;
  final TimeSlotService _timeSlotService;

  AppointmentBloc(this._repository, this._timeSlotService)
    : super(
        AppointmentState(selectedDate: Jalali.now(), loadingAppointments: true),
      ) {
    on<LoadInitialData>(_onLoadInitialData);
    on<LoadMoreSearchResults>(_onLoadMoreSearchResults); // ⬅️ جدید
    on<SelectDate>(_onSelectDate);
    on<SelectSlot>(_onSelectSlot);
    on<ToggleForm>(_onToggleForm);
    on<CloseForm>(_onCloseForm);
    on<UpdateName>(_onUpdateName);
    on<UpdatePhone>(_onUpdatePhone);
    on<SubmitReservation>(_onSubmitReservation);
    on<ClearForm>(_onClearForm);
    on<SearchAppointments>(_onSearchAppointments);
    on<ClearSearchResults>(_onClearSearchResults);
    on<ResetError>(_onResetError);
    on<ResetSuccess>(_onResetSuccess);
  }

  // ============================================================
  // SEARCH (صفحه اول)
  // ============================================================
  Future<void> _onSearchAppointments(
    SearchAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    const int pageSize = 10;

    emit(
      state.copyWith(
        isSearching: true,
        error: null,
        searchResults: [],
        hasSearched: true,
        currentOffset: 0,
        currentPhone: event.phone,
        hasMore: true,
      ),
    );

    final result = await _repository.searchAppointments(
      profileId: event.profileId,
      phone: event.phone,
      offset: 0,
      limit: pageSize,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          isSearching: false,
          error: failure.message,
          searchResults: [],
          hasMore: false,
        ),
      ),
      (results) => emit(
        state.copyWith(
          isSearching: false,
          searchResults: results,
          currentOffset: results.length,
          hasMore: results.length == pageSize,
          error: results.isEmpty ? 'هیچ رزروی برای این شماره پیدا نشد' : null,
        ),
      ),
    );
  }

  // ============================================================
  // LOAD MORE
  // ============================================================
  Future<void> _onLoadMoreSearchResults(
    LoadMoreSearchResults event,
    Emitter<AppointmentState> emit,
  ) async {
    const int pageSize = 10;

    if (state.isLoadingMore || !state.hasMore) return;

    emit(state.copyWith(isLoadingMore: true));

    final result = await _repository.searchAppointments(
      profileId: event.profileId,
      phone: event.phone,
      offset: state.currentOffset,
      limit: pageSize,
    );

    result.fold(
      (failure) =>
          emit(state.copyWith(isLoadingMore: false, error: failure.message)),
      (newResults) {
        final allResults = [...state.searchResults, ...newResults];
        emit(
          state.copyWith(
            searchResults: allResults,
            currentOffset: allResults.length,
            hasMore: newResults.length == pageSize,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  // ============================================================
  // LOAD INITIAL DATA
  // ============================================================
  Future<void> _onLoadInitialData(
    LoadInitialData event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(state.copyWith(loading: true, error: null, loadingAppointments: true));

    debugPrint('🔵 LoadInitialData called for profileId: ${event.profileId}');

    final result = await _repository.getWorkingHours(event.profileId);

    result.fold(
      (failure) {
        debugPrint('🔴 Error loading working hours: ${failure.message}');
        emit(
          state.copyWith(
            loading: false,
            error: failure.message,
            loadingAppointments: false,
          ),
        );
      },
      (workingHours) {
        debugPrint('🟢 WorkingHours loaded: ${workingHours.length} items');
        debugPrint('🟢 WorkingHours data: $workingHours');

        final activeDays = workingHours.map((wh) => wh.dayOfWeek).toList();
        debugPrint('🟢 ActiveDays: $activeDays');

        emit(
          state.copyWith(
            loading: false,
            workingHours: workingHours,
            activeDays: activeDays,
            loadingAppointments: true,
          ),
        );

        add(SelectDate(date: state.selectedDate, profileId: event.profileId));
      },
    );
  }

  Future<void> _onSelectDate(
    SelectDate event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(
      AppointmentState(
        loading: false,
        loadingAppointments: true,
        error: null,
        workingHours: state.workingHours,
        appointments: const [],
        timeSlots: const [],
        activeDays: state.activeDays,
        selectedDate: event.date,
        selectedSlot: null,
        showForm: false,
        isSubmitting: false,
        name: '',
        phone: '',
        isNameValid: false,
        isPhoneValid: false,
        nameValidationMessage: '',
        phoneValidationMessage: '',
        hasSearched: false,
      ),
    );

    final dateString =
        "${event.date.year}-${event.date.month.toString().padLeft(2, '0')}-${event.date.day.toString().padLeft(2, '0')}";

    final appointmentsResult = await _repository.getAppointmentsByDate(
      event.profileId,
      dateString,
    );

    appointmentsResult.fold(
      (failure) => emit(
        state.copyWith(
          loadingAppointments: false,
          error: failure.message,
          selectedSlot: null,
          timeSlots: const [],
        ),
      ),
      (appointments) {
        final weekDay = event.date.weekDay;
        final workingHour = _timeSlotService.getWorkingHourForDay(
          weekDay,
          state.workingHours,
        );

        List<TimeSlot> timeSlots = [];
        if (workingHour != null) {
          final rawSlots = _timeSlotService.generateTimeSlots(workingHour);

          final today = Jalali.now();
          final isToday =
              event.date.year == today.year &&
              event.date.month == today.month &&
              event.date.day == today.day;

          final now = TimeOfDay.now();
          final nowMinutes = now.hour * 60 + now.minute;

          timeSlots = _timeSlotService.processSlotsWithAppointments(
            slots: rawSlots,
            appointments: appointments,
            isToday: isToday,
            nowMinutes: nowMinutes,
          );
        }

        emit(
          state.copyWith(
            loadingAppointments: false,
            appointments: appointments,
            timeSlots: timeSlots,
            selectedSlot: null,
            showForm: false,
            name: '',
            phone: '',
            isNameValid: false,
            isPhoneValid: false,
            nameValidationMessage: '',
            phoneValidationMessage: '',
          ),
        );
      },
    );
  }

  // ============================================================
  // SELECT SLOT
  // ============================================================

  void _onSelectSlot(SelectSlot event, Emitter<AppointmentState> emit) {
    emit(
      state.copyWith(
        selectedSlot: event.slot,
        showForm: false,
        name: '',
        phone: '',
        isNameValid: false,
        isPhoneValid: false,
        nameValidationMessage: '',
        phoneValidationMessage: '',
      ),
    );
  }

  // ============================================================
  // FORM
  // ============================================================

  void _onToggleForm(ToggleForm event, Emitter<AppointmentState> emit) {
    if (state.showForm) {
      emit(
        state.copyWith(
          showForm: false,
          name: '',
          phone: '',
          isNameValid: false,
          isPhoneValid: false,
          nameValidationMessage: '',
          phoneValidationMessage: '',
        ),
      );
    } else {
      emit(state.copyWith(showForm: true));
    }
  }

  void _onCloseForm(CloseForm event, Emitter<AppointmentState> emit) {
    emit(
      state.copyWith(
        showForm: false,
        name: '',
        phone: '',
        isNameValid: false,
        isPhoneValid: false,
        nameValidationMessage: '',
        phoneValidationMessage: '',
      ),
    );
  }

  void _onClearForm(ClearForm event, Emitter<AppointmentState> emit) {
    emit(
      state.copyWith(
        name: '',
        phone: '',
        isNameValid: false,
        isPhoneValid: false,
        nameValidationMessage: '',
        phoneValidationMessage: '',
      ),
    );
  }

  // ============================================================
  // UPDATE FORM FIELDS
  // ============================================================

  void _onUpdateName(UpdateName event, Emitter<AppointmentState> emit) {
    final name = event.name.trim();
    final isValid = name.length >= 3;
    final validationMessage = isValid ? '✅ نام تایید شد' : '';

    emit(
      state.copyWith(
        name: event.name,
        isNameValid: isValid,
        nameValidationMessage: validationMessage,
      ),
    );
  }

  void _onUpdatePhone(UpdatePhone event, Emitter<AppointmentState> emit) {
    final phone = event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '');
    final isValid = phone.length == 11 && phone.startsWith('09');
    final validationMessage = isValid ? '✅ شماره تایید شد' : '';

    emit(
      state.copyWith(
        phone: event.phone,
        isPhoneValid: isValid,
        phoneValidationMessage: validationMessage,
      ),
    );
  }

  // ============================================================
  // SUBMIT RESERVATION
  // ============================================================

  Future<void> _onSubmitReservation(
    SubmitReservation event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state.selectedSlot == null) return;

    emit(state.copyWith(isSubmitting: true, error: null, successMessage: null));

    final dateString =
        "${state.selectedDate.year}-${state.selectedDate.month.toString().padLeft(2, '0')}-${state.selectedDate.day.toString().padLeft(2, '0')}";

    final result = await _repository.createAppointment(
      profileId: event.profileId,
      userFullname: event.name.trim(),
      userPhone: event.phone.trim().replaceAll(RegExp(r'[^0-9]'), ''),
      appointmentDate: dateString,
      appointmentTimeStart: state.selectedSlot!.startTime,
      appointmentTimeEnd: state.selectedSlot!.endTime,
      serviceDuration: state.selectedSlot!.duration,
    );

    result.fold(
      (failure) =>
          emit(state.copyWith(isSubmitting: false, error: failure.message)),
      (newAppointment) {
        // Update appointments list
        final updatedAppointments = List<Appointment>.from(state.appointments)
          ..add(newAppointment);

        // Regenerate slots with new appointment
        final weekDay = state.selectedDate.weekDay;
        final workingHour = _timeSlotService.getWorkingHourForDay(
          weekDay,
          state.workingHours,
        );

        List<TimeSlot> timeSlots = [];
        if (workingHour != null) {
          final rawSlots = _timeSlotService.generateTimeSlots(workingHour);

          final today = Jalali.now();
          final isToday =
              state.selectedDate.year == today.year &&
              state.selectedDate.month == today.month &&
              state.selectedDate.day == today.day;

          final now = TimeOfDay.now();
          final nowMinutes = now.hour * 60 + now.minute;

          timeSlots = _timeSlotService.processSlotsWithAppointments(
            slots: rawSlots,
            appointments: updatedAppointments,
            isToday: isToday,
            nowMinutes: nowMinutes,
          );
        }

        emit(
          AppointmentState(
            loading: false,
            loadingAppointments: false,
            isSearching: false,
            isSubmitting: false,
            error: null,
            successMessage: '✅ رزرو شما با موفقیت ثبت شد',
            workingHours: state.workingHours,
            activeDays: state.activeDays,
            appointments: updatedAppointments,
            timeSlots: timeSlots,
            searchResults: const [],
            selectedDate: state.selectedDate,
            selectedSlot: null,
            showForm: false,
            name: '',
            phone: '',
            isNameValid: false,
            isPhoneValid: false,
            nameValidationMessage: '',
            phoneValidationMessage: '',
            hasSearched: false,
          ),
        );
      },
    );
  }

  void _onClearSearchResults(
    ClearSearchResults event,
    Emitter<AppointmentState> emit,
  ) {
    emit(
      state.copyWith(
        searchResults: [],
        isSearching: false,
        error: null,
        hasSearched: false,
      ),
    );
  }

  // ============================================================
  // RESET
  // ============================================================

  void _onResetError(ResetError event, Emitter<AppointmentState> emit) {
    emit(state.copyWith(clearError: true));
  }

  void _onResetSuccess(ResetSuccess event, Emitter<AppointmentState> emit) {
    emit(state.copyWith(clearSuccess: true));
  }
}
