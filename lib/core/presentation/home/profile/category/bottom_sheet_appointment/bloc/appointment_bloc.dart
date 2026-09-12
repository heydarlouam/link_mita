// // lib/core/presentation/home/bloc/appointment_bloc.dart
// import 'dart:async';
// import 'package:bloc/bloc.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/models/appointment_model.dart';
// import 'package:link_mita/core/data/repositories/appointment_repository.dart';
// import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_event.dart';
// import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_state.dart';
// import 'package:link_mita/config/util/date_utils.dart';
//
// import 'package:shamsi_date/shamsi_date.dart';
//
//
//
// @injectable
// class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
//   final AppointmentRepository _repository;
//
//   AppointmentBloc(this._repository) : super(AppointmentState.initial()) {
//     on<AppointmentStarted>(_onStarted);
//     on<LoadAvailableSlots>(_onLoadAvailableSlots);
//     on<LoadMonthlyAppointments>(_onLoadMonthlyAppointments);
//     on<SelectDate>(_onSelectDate);
//     on<SelectTime>(_onSelectTime);
//     on<ChangeMonth>(_onChangeMonth);
//     on<SubmitReservation>(_onSubmitReservation);
//     on<OpenForm>(_onOpenForm);
//     on<CloseForm>(_onCloseForm);
//     on<ResetError>(_onResetError);
//     on<ResetSuccess>(_onResetSuccess);
//
//     // ✅ اضافه کردن هندلرهای جستجو
//     on<SearchAppointments>(_onSearchAppointments);
//     on<ClearSearchResults>(_onClearSearchResults);
//     // ✅ هندلرهای جدید
//     on<ValidateFormFields>(_onValidateFormFields);
//     on<ClearFormErrors>(_onClearFormErrors);
//
//     on<ResetForm>(_onResetForm);
//     on<UpdateFullname>(_onUpdateFullname);
//     on<UpdatePhone>(_onUpdatePhone);
//   }
// // lib/core/presentation/home/bloc/appointment_bloc.dart
//
// // ✅ متد به‌روزرسانی نام
//   void _onUpdateFullname(UpdateFullname event, Emitter<AppointmentState> emit) {
//     final fullname = event.fullname.trim();
//     final bool isValid = fullname.length >= 3;
//     final String? error = isValid ? null : 'نام و نام خانوادگی باید حداقل ۳ حرف باشد';
//     final String validationMessage = isValid ? '✅ نام تایید شد' : '';
//
//     final isFormValid = isValid && _checkPhoneValidity(state.phone);
//
//     emit(state.copyWith(
//       fullname: fullname,
//       fullnameError: error,
//       isFormValid: isFormValid,
//       isNameValid: isValid,
//       nameValidationMessage: validationMessage,
//     ));
//   }
//
// // ✅ متد به‌روزرسانی شماره تلفن
//   void _onUpdatePhone(UpdatePhone event, Emitter<AppointmentState> emit) {
//     final phone = event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '');
//     final bool isValid = phone.length == 11 && phone.startsWith('09');
//     final String? error = isValid ? null : 'شماره باید ۱۱ رقم و با ۰۹ شروع شود';
//     final String validationMessage = isValid ? '✅ شماره تایید شد' : '';
//
//     final isFormValid = _checkNameValidity(state.fullname) && isValid;
//
//     emit(state.copyWith(
//       phone: phone,
//       phoneError: error,
//       isFormValid: isFormValid,
//       isPhoneValid: isValid,
//       phoneValidationMessage: validationMessage,
//     ));
//   }
//
// // ✅ متدهای کمکی برای بررسی اعتبار
//   bool _checkNameValidity(String fullname) {
//     return fullname.trim().length >= 3;
//   }
//
//   bool _checkPhoneValidity(String phone) {
//     final cleanPhone = phone.trim().replaceAll(RegExp(r'[^0-9]'), '');
//     return cleanPhone.length == 11 && cleanPhone.startsWith('09');
//   }
//
// // ✅ به‌روزرسانی _onCloseForm برای ریست کامل فرم
//   void _onCloseForm(CloseForm event, Emitter<AppointmentState> emit) {
//     emit(state.copyWith(
//       showForm: false,
//       fullname: '',
//       phone: '',
//       fullnameError: null,
//       phoneError: null,
//       isFormValid: false,
//       isNameValid: false,
//       isPhoneValid: false,
//       nameValidationMessage: '',
//       phoneValidationMessage: '',
//     ));
//   }
//
// // ✅ به‌روزرسانی _onResetForm
//   void _onResetForm(ResetForm event, Emitter<AppointmentState> emit) {
//     emit(state.copyWith(
//       fullname: '',
//       phone: '',
//       fullnameError: null,
//       phoneError: null,
//       isFormValid: false,
//       showForm: false,
//       isNameValid: false,
//       isPhoneValid: false,
//       nameValidationMessage: '',
//       phoneValidationMessage: '',
//     ));
//   }
//
//
//   // ✅ به‌روزرسانی _onValidateFormFields
//   void _onValidateFormFields(ValidateFormFields event, Emitter<AppointmentState> emit) {
//     final nameValid = event.fullname.trim().length >= 3;
//     final phoneValid = event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '').length == 11
//         && event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '').startsWith('09');
//
//     final nameError = nameValid ? null : 'نام و نام خانوادگی باید حداقل ۳ حرف باشد';
//     final phoneError = phoneValid ? null : 'شماره باید ۱۱ رقم و با ۰۹ شروع شود';
//
//     emit(state.copyWith(
//       fullname: event.fullname,
//       phone: event.phone,
//       fullnameError: nameError,
//       phoneError: phoneError,
//       isFormValid: nameValid && phoneValid,
//       isNameValid: nameValid,
//       isPhoneValid: phoneValid,
//       nameValidationMessage: nameValid ? '✅ نام تایید شد' : '',
//       phoneValidationMessage: phoneValid ? '✅ شماره تایید شد' : '',
//     ));
//   }
//
//   // // ✅ به‌روزرسانی _onCloseForm برای ریست کامل فرم
//
//   void _onClearFormErrors(ClearFormErrors event, Emitter<AppointmentState> emit) {
//     emit(state.copyWith(
//       fullnameError: null,
//       phoneError: null,
//     ));
//   }
//
//
// // ✅ به‌روزرسانی _onSelectDate برای ریست فرم
//   Future<void> _onSelectDate(
//       SelectDate event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     final selectedMonth = DateTime(event.date.year, event.date.month, 1);
//     final prevMonth = DateTime(event.date.year, event.date.month - 1, 1);
//     final nextMonth = DateTime(event.date.year, event.date.month + 1, 1);
//
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: selectedMonth,
//     ));
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: prevMonth,
//     ));
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: nextMonth,
//     ));
//
//     // بررسی می‌کنیم که آیا فرم باز است
//     if (state.showForm) {
//       emit(state.copyWith(
//         selectedDate: event.date,
//         selectedTime: null,
//         showForm: false,
//         fullname: '',
//         phone: '',
//         fullnameError: null,
//         phoneError: null,
//         isFormValid: false,
//         isNameValid: false,
//         isPhoneValid: false,
//         nameValidationMessage: '',
//         phoneValidationMessage: '',
//       ));
//     } else {
//       emit(state.copyWith(
//         selectedDate: event.date,
//         selectedTime: null,
//       ));
//     }
//   }
//
//   void _onSelectTime(SelectTime event, Emitter<AppointmentState> emit) {
//     // اگر فرم باز است و زمان تغییر می‌کند
//     if (state.showForm) {
//       // بررسی می‌کنیم که آیا اطلاعات فرم وارد شده است یا خیر
//       final hasFormData = state.fullname.isNotEmpty || state.phone.isNotEmpty;
//
//       if (hasFormData) {
//         // اگر اطلاعات وارد شده است، فقط فرم را می‌بندیم ولی اطلاعات را حفظ می‌کنیم
//         emit(state.copyWith(
//           selectedTime: event.time,
//           showForm: false,
//           // اطلاعات فرم را حفظ می‌کنیم
//           fullname: state.fullname,
//           phone: state.phone,
//           isNameValid: state.isNameValid,
//           isPhoneValid: state.isPhoneValid,
//           nameValidationMessage: state.nameValidationMessage,
//           phoneValidationMessage: state.phoneValidationMessage,
//           isFormValid: state.isFormValid,
//         ));
//       } else {
//         // اگر اطلاعاتی وارد نشده است، همه چیز را ریست می‌کنیم
//         emit(state.copyWith(
//           selectedTime: event.time,
//           showForm: false,
//           fullname: '',
//           phone: '',
//           fullnameError: null,
//           phoneError: null,
//           isFormValid: false,
//           isNameValid: false,
//           isPhoneValid: false,
//           nameValidationMessage: '',
//           phoneValidationMessage: '',
//         ));
//       }
//     } else {
//       // اگر فرم باز نباشد، فقط زمان را تغییر می‌دهیم
//       emit(state.copyWith(selectedTime: event.time));
//     }
//   }
//   // lib/core/presentation/home/bloc/appointment_bloc.dart
//
// // ✅ به‌روزرسانی _onSubmitReservation
//   Future<void> _onSubmitReservation(
//       SubmitReservation event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     // اعتبارسنجی نهایی با پیام‌های جدید
//     final nameValid = event.fullname.trim().length >= 3;
//     final phoneValid = event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '').length == 11
//         && event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '').startsWith('09');
//
//     if (!nameValid || !phoneValid) {
//       emit(state.copyWith(
//         fullnameError: nameValid ? null : 'نام و نام خانوادگی باید حداقل ۳ حرف باشد',
//         phoneError: phoneValid ? null : 'شماره باید ۱۱ رقم و با ۰۹ شروع شود',
//         isFormValid: false,
//         isNameValid: nameValid,
//         isPhoneValid: phoneValid,
//         nameValidationMessage: nameValid ? '✅ نام تایید شد' : '',
//         phoneValidationMessage: phoneValid ? '✅ شماره تایید شد' : '',
//       ));
//       return;
//     }
//
//     // شروع فرآیند ثبت
//     emit(state.copyWith(
//       isSubmitting: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     final result = await _repository.createAppointment(
//       profileId: event.profileId,
//       fullname: event.fullname,
//       phone: event.phone,
//       date: event.date,
//       time: event.time,
//     );
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         isSubmitting: false,
//         errorMessage: failure.message,
//       )),
//           (response) async {
//         if (!response.success) {
//           emit(state.copyWith(
//             isSubmitting: false,
//             errorMessage: response.error ?? 'خطا در ثبت رزرو',
//           ));
//           return;
//         }
//
//         final appointmentData = response.appointment ?? {};
//         final appointmentTime = appointmentData['appointment_time'] as String?;
//         final appointmentDate = appointmentData['appointment_date_only'] as String?;
//
//         if (appointmentTime != null) {
//           // به‌روزرسانی لیست زمان‌های رزرو شده
//           final updatedBookedSlots = List<String>.from(state.bookedSlots)..add(appointmentTime);
//           final updatedAvailableSlots = state.allSlots
//               .where((slot) => !updatedBookedSlots.contains(slot))
//               .toList();
//
//           // به‌روزرسانی رزروهای ماهانه
//           final updatedMonthlyAppointments = Map<String, List<AppointmentModel>>.from(
//             state.monthlyAppointments,
//           );
//
//           if (appointmentDate != null) {
//             final newDoc = AppointmentModel(
//               $id: appointmentData['\$id'] as String?,
//               profile_id: event.profileId,
//               user_fullname: event.fullname,
//               user_phone: event.phone,
//               appointment_date: appointmentData['appointment_date'] as String?,
//               appointment_date_only: appointmentDate,
//               appointment_time: appointmentTime,
//               status: ['registered'],
//             );
//
//             if (updatedMonthlyAppointments.containsKey(appointmentDate)) {
//               updatedMonthlyAppointments[appointmentDate]!.add(newDoc);
//             } else {
//               updatedMonthlyAppointments[appointmentDate] = [newDoc];
//             }
//           }
//
//           final updatedDaysWithAppointments = Set<String>.from(state.daysWithAppointments);
//           if (appointmentDate != null) {
//             updatedDaysWithAppointments.add(appointmentDate);
//           }
//
//           // ✅ ثبت موفق - ریست کامل فرم
//           emit(state.copyWith(
//             isSubmitting: false,
//             availableSlots: updatedAvailableSlots,
//             bookedSlots: updatedBookedSlots,
//             monthlyAppointments: updatedMonthlyAppointments,
//             daysWithAppointments: updatedDaysWithAppointments,
//             selectedTime: null,
//             showForm: false,
//             successMessage: '✅ رزرو شما با موفقیت ثبت شد',
//             errorMessage: null,
//             // ✅ ریست کامل فرم
//             fullname: '',
//             phone: '',
//             fullnameError: null,
//             phoneError: null,
//             isFormValid: false,
//             isNameValid: false,
//             isPhoneValid: false,
//             nameValidationMessage: '',
//             phoneValidationMessage: '',
//           ));
//         } else {
//           // ✅ ثبت موفق - ریست کامل فرم (حالت دوم)
//           emit(state.copyWith(
//             isSubmitting: false,
//             successMessage: '✅ رزرو شما با موفقیت ثبت شد',
//             // ✅ ریست کامل فرم
//             fullname: '',
//             phone: '',
//             fullnameError: null,
//             phoneError: null,
//             isFormValid: false,
//             isNameValid: false,
//             isPhoneValid: false,
//             nameValidationMessage: '',
//             phoneValidationMessage: '',
//             showForm: false,
//           ));
//         }
//       },
//     );
//   }
//
//
//   Future<void> _onSearchAppointments(
//       SearchAppointments event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     emit(state.copyWith(
//       isSearching: true,
//       errorMessage: null,
//       searchResults: [],
//       hasSearched: true, // ✅ ذخیره وضعیت جستجو
//     ));
//
//     final result = await _repository.searchAppointments(
//       profileId: event.profileId,
//       phone: event.phone,
//     );
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         isSearching: false,
//         errorMessage: failure.message,
//         searchResults: [],
//       )),
//           (results) => emit(state.copyWith(
//         isSearching: false,
//         searchResults: results,
//         errorMessage: results.isEmpty ? 'هیچ رزروی برای این شماره پیدا نشد' : null,
//       )),
//     );
//   }
//
//   // ✅ به‌روزرسانی _onClearSearchResults برای ریست hasSearched
//   void _onClearSearchResults(
//       ClearSearchResults event,
//       Emitter<AppointmentState> emit,
//       ) {
//     emit(state.copyWith(
//       searchResults: [],
//       isSearching: false,
//       errorMessage: null,
//       hasSearched: false,
//     ));
//   }
//
//   void _onStarted(
//       AppointmentStarted event,
//       Emitter<AppointmentState> emit,
//       ) {
//     final now = DateTime.now();
//
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: now,
//     ));
//
//     add(LoadAvailableSlots(
//       profileId: event.profileId,
//       date: now,
//     ));
//   }
//
//   Future<void> _onLoadAvailableSlots(
//       LoadAvailableSlots event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     emit(state.copyWith(
//       isLoading: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     final result = await _repository.getAvailableSlots(
//       event.profileId,
//       DateUtils_tm.toPersianDate(event.date),
//     );
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         isLoading: false,
//         errorMessage: failure.message,
//         availableSlots: [],
//         selectedTime: null,
//       )),
//           (response) {
//         // ✅ اگر هیچ زمان خالی وجود نداشت، selectedTime را null کن
//         String? selectedTime = state.selectedTime;
//         if (response.availableSlots.isEmpty) {
//           selectedTime = null;
//         } else if (selectedTime != null && !response.availableSlots.contains(selectedTime)) {
//           selectedTime = null;
//         }
//
//         emit(state.copyWith(
//           isLoading: false,
//           availableSlots: response.availableSlots,
//           bookedSlots: response.bookedSlots,
//           allSlots: response.allSlots,
//           selectedTime: selectedTime,
//           selectedDate: event.date,
//           errorMessage: null,
//         ));
//       },
//     );
//   }
//
//
//   Future<void> _onLoadMonthlyAppointments(
//       LoadMonthlyAppointments event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     final jalaliMonth = Jalali.fromDateTime(event.month);
//     final persianYear = jalaliMonth.year;
//     final persianMonth = jalaliMonth.month;
//
//     final result = await _repository.getMonthlyAppointments(
//       event.profileId,
//       persianYear,
//       persianMonth,
//     );
//
//     result.fold(
//           (failure) {
//         print('Error loading monthly appointments: ${failure.message}');
//       },
//           (response) {
//         final appointments = response['appointments'] as List? ?? [];
//         final grouped = <String, List<AppointmentModel>>{};
//
//         for (var item in appointments) {
//           final doc = item as Map<String, dynamic>;
//           final date = doc['appointment_date_only'] as String? ?? '';
//           if (date.isNotEmpty) {
//             if (!grouped.containsKey(date)) {
//               grouped[date] = [];
//             }
//             grouped[date]!.add(AppointmentModel.fromJson(doc));
//           }
//         }
//
//         final mergedAppointments = Map<String, List<AppointmentModel>>.from(
//           state.monthlyAppointments,
//         );
//         final mergedDays = Set<String>.from(state.daysWithAppointments);
//
//         grouped.forEach((date, docs) {
//           if (mergedAppointments.containsKey(date)) {
//             final existingIds = mergedAppointments[date]!.map((d) => d.$id).toSet();
//             final newDocs = docs.where((d) => !existingIds.contains(d.$id)).toList();
//             mergedAppointments[date]!.addAll(newDocs);
//           } else {
//             mergedAppointments[date] = docs;
//             mergedDays.add(date);
//           }
//         });
//
//         emit(state.copyWith(
//           monthlyAppointments: mergedAppointments,
//           daysWithAppointments: mergedDays,
//         ));
//       },
//     );
//   }
//
//   void _onChangeMonth(
//       ChangeMonth event,
//       Emitter<AppointmentState> emit,
//       ) {
//     final newMonth = DateTime(
//       state.currentMonth.year,
//       state.currentMonth.month + event.offset,
//       1,
//     );
//     emit(state.copyWith(currentMonth: newMonth));
//
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: newMonth,
//     ));
//   }
//
//   void _onOpenForm(
//       OpenForm event,
//       Emitter<AppointmentState> emit,
//       ) {
//     // ✅ فقط زمانی فرم باز می‌شود که زمان انتخاب شده باشد
//     if (state.selectedTime == null || state.selectedTime!.isEmpty) {
//       return;
//     }
//
//     // ✅ بررسی اینکه روز پر نباشد
//     if (state.selectedDate != null) {
//       final dateString = DateUtils_tm.toPersianDate(state.selectedDate);
//       final appointmentCount = state.monthlyAppointments[dateString]?.length ?? 0;
//       final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
//       if (appointmentCount >= totalCapacity) {
//         return;
//       }
//     }
//
//     emit(state.copyWith(showForm: true));
//   }
//
//
//   void _onResetError(
//       ResetError event,
//       Emitter<AppointmentState> emit,
//       ) {
//     emit(state.copyWith(clearError: true));
//   }
//
//   void _onResetSuccess(
//       ResetSuccess event,
//       Emitter<AppointmentState> emit,
//       ) {
//     emit(state.copyWith(clearSuccess: true));
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/data/repositories/appointment_repository.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/time_slot_service.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:injectable/injectable.dart';
import 'appointment_event.dart';
import 'appointment_state.dart';



@injectable
class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final AppointmentRepository _repository;
  final TimeSlotService _timeSlotService;

  AppointmentBloc(
      this._repository,
      this._timeSlotService,
      ) : super(AppointmentState(
    selectedDate: Jalali.now(),
    loadingAppointments: true,
  )) {
    on<LoadInitialData>(_onLoadInitialData);
    on<LoadMoreSearchResults>(_onLoadMoreSearchResults);  // ⬅️ جدید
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

    emit(state.copyWith(
      isSearching: true,
      error: null,
      searchResults: [],
      hasSearched: true,
      currentOffset: 0,
      currentPhone: event.phone,
      hasMore: true,
    ));

    final result = await _repository.searchAppointments(
      profileId: event.profileId,
      phone: event.phone,
      offset: 0,
      limit: pageSize,
    );

    result.fold(
          (failure) => emit(state.copyWith(
        isSearching: false,
        error: failure.message,
        searchResults: [],
        hasMore: false,
      )),
          (results) => emit(state.copyWith(
        isSearching: false,
        searchResults: results,
        currentOffset: results.length,
        hasMore: results.length == pageSize,
        error: results.isEmpty ? 'هیچ رزروی برای این شماره پیدا نشد' : null,
      )),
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
          (failure) => emit(state.copyWith(
        isLoadingMore: false,
        error: failure.message,
      )),
          (newResults) {
        final allResults = [...state.searchResults, ...newResults];
        emit(state.copyWith(
          searchResults: allResults,
          currentOffset: allResults.length,
          hasMore: newResults.length == pageSize,
          isLoadingMore: false,
        ));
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

    print('🔵 LoadInitialData called for profileId: ${event.profileId}');

    final result = await _repository.getWorkingHours(event.profileId);

    result.fold(
          (failure) {
        print('🔴 Error loading working hours: ${failure.message}');
        emit(state.copyWith(
          loading: false,
          error: failure.message,
          loadingAppointments: false,
        ));
      },
          (workingHours) {
        print('🟢 WorkingHours loaded: ${workingHours.length} items');
        print('🟢 WorkingHours data: $workingHours');

        final activeDays = workingHours.map((wh) => wh.dayOfWeek).toList();
        print('🟢 ActiveDays: $activeDays');

        emit(state.copyWith(
          loading: false,
          workingHours: workingHours,
          activeDays: activeDays,
          loadingAppointments: true,
        ));

        add(SelectDate(date: state.selectedDate, profileId: event.profileId));
      },
    );
  }


  Future<void> _onSelectDate(
      SelectDate event,
      Emitter<AppointmentState> emit,
      ) async {
    emit(AppointmentState(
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
    ));

    final dateString =
        "${event.date.year}-${event.date.month.toString().padLeft(2, '0')}-${event.date.day.toString().padLeft(2, '0')}";

    final appointmentsResult = await _repository.getAppointmentsByDate(
      event.profileId,
      dateString,
    );

    appointmentsResult.fold(
          (failure) => emit(state.copyWith(
        loadingAppointments: false,
        error: failure.message,
        selectedSlot: null,
        timeSlots: const [],
      )),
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

        emit(state.copyWith(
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
        ));
      },
    );
  }

  // ============================================================
  // SELECT SLOT
  // ============================================================

  void _onSelectSlot(
      SelectSlot event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(
      selectedSlot: event.slot,
      showForm: false,
      name: '',
      phone: '',
      isNameValid: false,
      isPhoneValid: false,
      nameValidationMessage: '',
      phoneValidationMessage: '',
    ));
  }

  // ============================================================
  // FORM
  // ============================================================

  void _onToggleForm(
      ToggleForm event,
      Emitter<AppointmentState> emit,
      ) {
    if (state.showForm) {
      emit(state.copyWith(
        showForm: false,
        name: '',
        phone: '',
        isNameValid: false,
        isPhoneValid: false,
        nameValidationMessage: '',
        phoneValidationMessage: '',
      ));
    } else {
      emit(state.copyWith(showForm: true));
    }
  }

  void _onCloseForm(
      CloseForm event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(
      showForm: false,
      name: '',
      phone: '',
      isNameValid: false,
      isPhoneValid: false,
      nameValidationMessage: '',
      phoneValidationMessage: '',
    ));
  }

  void _onClearForm(
      ClearForm event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(
      name: '',
      phone: '',
      isNameValid: false,
      isPhoneValid: false,
      nameValidationMessage: '',
      phoneValidationMessage: '',
    ));
  }

  // ============================================================
  // UPDATE FORM FIELDS
  // ============================================================

  void _onUpdateName(
      UpdateName event,
      Emitter<AppointmentState> emit,
      ) {
    final name = event.name.trim();
    final isValid = name.length >= 3;
    final validationMessage = isValid ? '✅ نام تایید شد' : '';

    emit(state.copyWith(
      name: event.name,
      isNameValid: isValid,
      nameValidationMessage: validationMessage,
    ));
  }

  void _onUpdatePhone(
      UpdatePhone event,
      Emitter<AppointmentState> emit,
      ) {
    final phone = event.phone.trim().replaceAll(RegExp(r'[^0-9]'), '');
    final isValid = phone.length == 11 && phone.startsWith('09');
    final validationMessage = isValid ? '✅ شماره تایید شد' : '';

    emit(state.copyWith(
      phone: event.phone,
      isPhoneValid: isValid,
      phoneValidationMessage: validationMessage,
    ));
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
          (failure) => emit(state.copyWith(
        isSubmitting: false,
        error: failure.message,
      )),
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

        emit(AppointmentState(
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
        ));
      },
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  // Future<void> _onSearchAppointments(
  //     SearchAppointments event,
  //     Emitter<AppointmentState> emit,
  //     ) async {
  //   emit(state.copyWith(
  //     isSearching: true,
  //     error: null,
  //     searchResults: [],
  //     hasSearched: true,
  //   ));
  //
  //   final result = await _repository.searchAppointments(
  //     profileId: event.profileId,
  //     phone: event.phone,
  //   );
  //
  //   result.fold(
  //         (failure) => emit(state.copyWith(
  //       isSearching: false,
  //       error: failure.message,
  //       searchResults: [],
  //     )),
  //         (results) => emit(state.copyWith(
  //       isSearching: false,
  //       searchResults: results,
  //       error: results.isEmpty ? 'هیچ رزروی برای این شماره پیدا نشد' : null,
  //     )),
  //   );
  // }

  void _onClearSearchResults(
      ClearSearchResults event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(
      searchResults: [],
      isSearching: false,
      error: null,
      hasSearched: false,
    ));
  }

  // ============================================================
  // RESET
  // ============================================================

  void _onResetError(
      ResetError event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(clearError: true));
  }

  void _onResetSuccess(
      ResetSuccess event,
      Emitter<AppointmentState> emit,
      ) {
    emit(state.copyWith(clearSuccess: true));
  }
}