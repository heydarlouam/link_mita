

//
// import 'package:appwrite/appwrite.dart';
// import 'package:appwrite/models.dart' show Document, Query, ID;
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:shamsi_date/shamsi_date.dart';
// import 'package:jalali_table_calendar_plus/jalali_table_calendar_plus.dart';
//
// // ============================================================
// // 0. Logger Utility
// // ============================================================
// class AppwriteLogger {
//   static const String tag = '🔵 APPWRITE';
//
//   static void info(String message) {
//     print('$tag 📘 INFO: $message');
//   }
//
//   static void success(String message) {
//     print('$tag ✅ SUCCESS: $message');
//   }
//
//   static void error(String message, [dynamic error]) {
//     print('$tag ❌ ERROR: $message');
//     if (error != null) {
//       print('$tag ❌ DETAILS: $error');
//     }
//   }
//
//   static void warning(String message) {
//     print('$tag ⚠️ WARNING: $message');
//   }
//
//   static void debug(String message) {
//     print('$tag 🔍 DEBUG: $message');
//   }
//
//   static void data(String message) {
//     print('$tag 📊 DATA: $message');
//   }
//
//   static void ui(String message) {
//     print('$tag 🎨 UI: $message');
//   }
//
//   static void timer(String message) {
//     print('$tag ⏱️ TIMER: $message');
//   }
//
//   static void section(String title) {
//     print('$tag ${'=' * 60}');
//     print('$tag 📌 $title');
//     print('$tag ${'=' * 60}');
//   }
// }
//
// // ============================================================
// // 1. Appwrite Service
// // ============================================================
// class AppwriteService {
//   static final AppwriteService _instance = AppwriteService._internal();
//   factory AppwriteService() => _instance;
//   AppwriteService._internal();
//
//   late Client client;
//   late Databases databases;
//
//   static const String databaseId = '6a33c3d8002c94b1221a';
//   static const String appointmentsCollection = 'appointments';
//   static const String profilesCollection = 'profiles';
//
//   void init() {
//     AppwriteLogger.section('INITIALIZING APPWRITE SERVICE');
//
//     try {
//       client = Client()
//           .setEndpoint('https://p.tmapp.ir/v1')
//           .setProject('6a33c3ab002a69762b8d')
//           .setSelfSigned(status: true);
//
//       databases = Databases(client);
//
//       AppwriteLogger.success('Appwrite client initialized successfully');
//     } catch (e) {
//       AppwriteLogger.error('Failed to initialize Appwrite client', e);
//       rethrow;
//     }
//   }
//
//   Future<Document> getProfile(String profileId) async {
//     AppwriteLogger.section('GET PROFILE');
//     AppwriteLogger.info('Fetching profile with ID: $profileId');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//       final result = await databases.getDocument(
//         databaseId: databaseId,
//         collectionId: profilesCollection,
//         documentId: profileId,
//       );
//       stopwatch.stop();
//       AppwriteLogger.timer('Profile fetch completed in ${stopwatch.elapsedMilliseconds}ms');
//       AppwriteLogger.success('Profile retrieved successfully');
//       return result;
//     } catch (e) {
//       AppwriteLogger.error('Failed to fetch profile for ID: $profileId', e);
//       throw Exception('خطا در دریافت پروفایل: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>> getMonthlyAppointments(
//       String profileId,
//       int year,
//       int month,
//       ) async {
//     AppwriteLogger.section('GET MONTHLY APPOINTMENTS');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Year: $year, Month: $month');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final jalaliMonth = Jalali(year, month, 1);
//       final daysInMonth = jalaliMonth.monthLength;
//
//       final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
//       final endDate = '$year-${month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';
//
//       List<Document> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.greaterThanEqual('appointment_date_only', startDate),
//           Query.lessThanEqual('appointment_date_only', endDate),
//           Query.orderAsc('appointment_date_only'),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: appointmentsCollection,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') || status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       final Map<String, List<Document>> groupedByDate = {};
//       for (var doc in allDocuments) {
//         final date = doc.data['appointment_date_only'] as String;
//         if (!groupedByDate.containsKey(date)) {
//           groupedByDate[date] = [];
//         }
//         groupedByDate[date]!.add(doc);
//       }
//
//       stopwatch.stop();
//       AppwriteLogger.success('Monthly appointments loaded: ${allDocuments.length} total');
//       return {
//         'appointments': allDocuments,
//         'groupedByDate': groupedByDate,
//         'total': allDocuments.length,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to get monthly appointments', e);
//       return {'error': 'خطا در دریافت رزروهای ماه: $e'};
//     }
//   }
//
//   Future<List<Document>> getAppointmentsForDate(
//       String profileId,
//       String date,
//       ) async {
//     AppwriteLogger.section('GET APPOINTMENTS FOR DATE');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Date: $date');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       List<Document> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.equal('appointment_date_only', date),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: appointmentsCollection,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') || status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       stopwatch.stop();
//       AppwriteLogger.success('Total appointments for date: ${allDocuments.length}');
//       return allDocuments;
//     } catch (e) {
//       AppwriteLogger.error('Failed to fetch appointments for date: $date', e);
//       throw Exception('خطا در دریافت رزروها: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>> getAvailableSlots(
//       String profileId,
//       String date,
//       ) async {
//     AppwriteLogger.section('GET AVAILABLE SLOTS');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Date: $date');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final profile = await getProfile(profileId);
//       if (!profile.data['is_active_reserve']) {
//         return {'error': 'سیستم رزرو غیرفعال است'};
//       }
//
//       final dateTime = DateTime.parse(date);
//       final dayName = getDayName(dateTime);
//       final workDays = List<String>.from(profile.data['work_days'] ?? []);
//       if (!workDays.contains(dayName)) {
//         return {'error': 'این روز تعطیل است'};
//       }
//
//       final appointments = await getAppointmentsForDate(profileId, date);
//
//       final startTime = profile.data['work_start_time'] ?? '09:00';
//       final endTime = profile.data['work_end_time'] ?? '18:00';
//
//       dynamic slotDurationDynamic = profile.data['slot_duration'] ?? 1;
//       int slotDuration;
//       if (slotDurationDynamic is String) {
//         slotDuration = int.tryParse(slotDurationDynamic) ?? 1;
//       } else if (slotDurationDynamic is int) {
//         slotDuration = slotDurationDynamic;
//       } else {
//         slotDuration = 1;
//       }
//
//       final allSlots = generateTimeSlots(startTime, endTime, slotDuration);
//       final bookedSlots = appointments.map((doc) => doc.data['appointment_time'] as String).toList();
//       final availableSlots = allSlots.where((slot) => !bookedSlots.contains(slot)).toList();
//
//       stopwatch.stop();
//       AppwriteLogger.success('Available slots: ${availableSlots.length}');
//
//       return {
//         'availableSlots': availableSlots,
//         'allSlots': allSlots,
//         'bookedSlots': bookedSlots,
//         'workStart': startTime,
//         'workEnd': endTime,
//         'slotDuration': slotDuration,
//         'profile': profile.data,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to get available slots', e);
//       return {'error': 'خطا: $e'};
//     }
//   }
//
//   Future<Map<String, dynamic>> createAppointment({
//     required String profileId,
//     required String fullname,
//     required String phone,
//     required String date,
//     required String time,
//   }) async {
//     AppwriteLogger.section('CREATE APPOINTMENT');
//     AppwriteLogger.info('User: $fullname, Phone: $phone');
//     AppwriteLogger.info('Date: $date, Time: $time');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final availability = await getAvailableSlots(profileId, date);
//       if (availability.containsKey('error')) {
//         return {'error': availability['error']};
//       }
//
//       final availableSlots = List<String>.from(availability['availableSlots'] ?? []);
//       if (!availableSlots.contains(time)) {
//         return {'error': 'این زمان قبلاً رزرو شده است'};
//       }
//
//       final dateTime = DateTime.parse('$date $time:00.000Z');
//       final appointment = await databases.createDocument(
//         databaseId: databaseId,
//         collectionId: appointmentsCollection,
//         documentId: ID.unique(),
//         data: {
//           'profile_id': profileId,
//           'user_fullname': fullname,
//           'user_phone': phone,
//           'appointment_date': dateTime.toIso8601String(),
//           'appointment_date_only': date,
//           'appointment_time': time,
//           'status': ['registered'],
//         },
//       );
//
//       stopwatch.stop();
//       AppwriteLogger.success('✅ Appointment created successfully!');
//       AppwriteLogger.data('Appointment ID: ${appointment.$id}');
//
//       return {
//         'success': true,
//         'appointment': appointment.data,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to create appointment', e);
//       return {'error': 'خطا در ثبت رزرو: $e'};
//     }
//   }
//
//   String getDayName(DateTime date) {
//     const days = ['saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday'];
//     return days[date.weekday % 7];
//   }
//
//   List<String> generateTimeSlots(String startTime, String endTime, int slotDuration) {
//     final slots = <String>[];
//     final startMinutes = parseTimeToMinutes(startTime);
//     final endMinutes = parseTimeToMinutes(endTime);
//
//     int current = startMinutes;
//     while (current < endMinutes) {
//       final hours = current ~/ 60;
//       final minutes = current % 60;
//       final timeString = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
//       slots.add(timeString);
//       current += slotDuration * 60;
//     }
//     return slots;
//   }
//
//   int parseTimeToMinutes(String time) {
//     final parts = time.split(':');
//     return int.parse(parts[0]) * 60 + int.parse(parts[1]);
//   }
// }
//
// // ============================================================
// // 2. BLoC Events
// // ============================================================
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
// // ============================================================
// // 3. BLoC State
// // ============================================================
// class AppointmentState extends Equatable {
//   final DateTime currentMonth;
//   final DateTime selectedDate;
//   final String? selectedTime;
//   final List<String> availableSlots;
//   final List<String> bookedSlots;
//   final List<String> allSlots;
//   final Map<String, List<Document>> monthlyAppointments;
//   final Set<String> daysWithAppointments;
//   final bool isLoading;
//   final bool isSubmitting;
//   final bool showForm;
//   final String? errorMessage;
//   final String? successMessage;
//
//   const AppointmentState({
//     required this.currentMonth,
//     required this.selectedDate,
//     this.selectedTime,
//     this.availableSlots = const [],
//     this.bookedSlots = const [],
//     this.allSlots = const [],
//     this.monthlyAppointments = const {},
//     this.daysWithAppointments = const {},
//     this.isLoading = false,
//     this.isSubmitting = false,
//     this.showForm = false,
//     this.errorMessage,
//     this.successMessage,
//   });
//
//   factory AppointmentState.initial() {
//     return AppointmentState(
//       currentMonth: DateTime.now(),
//       selectedDate: DateTime.now(),
//       selectedTime: null,
//       availableSlots: const [],
//       bookedSlots: const [],
//       allSlots: const [],
//       monthlyAppointments: const {},
//       daysWithAppointments: const {},
//       isLoading: false,
//       isSubmitting: false,
//       showForm: false,
//       errorMessage: null,
//       successMessage: null,
//     );
//   }
//
//   AppointmentState copyWith({
//     DateTime? currentMonth,
//     DateTime? selectedDate,
//     String? selectedTime,
//     List<String>? availableSlots,
//     List<String>? bookedSlots,
//     List<String>? allSlots,
//     Map<String, List<Document>>? monthlyAppointments,
//     Set<String>? daysWithAppointments,
//     bool? isLoading,
//     bool? isSubmitting,
//     bool? showForm,
//     String? errorMessage,
//     String? successMessage,
//     bool clearError = false,
//     bool clearSuccess = false,
//   }) {
//     return AppointmentState(
//       currentMonth: currentMonth ?? this.currentMonth,
//       selectedDate: selectedDate ?? this.selectedDate,
//       selectedTime: selectedTime ?? this.selectedTime,
//       availableSlots: availableSlots ?? this.availableSlots,
//       bookedSlots: bookedSlots ?? this.bookedSlots,
//       allSlots: allSlots ?? this.allSlots,
//       monthlyAppointments: monthlyAppointments ?? this.monthlyAppointments,
//       daysWithAppointments: daysWithAppointments ?? this.daysWithAppointments,
//       isLoading: isLoading ?? this.isLoading,
//       isSubmitting: isSubmitting ?? this.isSubmitting,
//       showForm: showForm ?? this.showForm,
//       errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
//       successMessage: clearSuccess ? null : successMessage ?? this.successMessage,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     currentMonth,
//     selectedDate,
//     selectedTime,
//     availableSlots,
//     bookedSlots,
//     allSlots,
//     monthlyAppointments,
//     daysWithAppointments,
//     isLoading,
//     isSubmitting,
//     showForm,
//     errorMessage,
//     successMessage,
//   ];
// }
//
// // ============================================================
// // 4. BLoC
// // ============================================================
// class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
//   final AppwriteService _appwrite = AppwriteService();
//
//   AppointmentBloc() : super(AppointmentState.initial()) {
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
//     AppwriteLogger.section('LOAD AVAILABLE SLOTS');
//     AppwriteLogger.info('Date: ${_formatDate(event.date)}');
//
//     emit(state.copyWith(
//       isLoading: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     try {
//       final result = await _appwrite.getAvailableSlots(
//         event.profileId,
//         _formatDate(event.date),
//       );
//
//       if (result.containsKey('error')) {
//         emit(state.copyWith(
//           isLoading: false,
//           errorMessage: result['error'] as String,
//           availableSlots: [],
//           selectedTime: null,
//         ));
//         return;
//       }
//
//       final availableSlots = List<String>.from(result['availableSlots'] ?? []);
//       final bookedSlots = List<String>.from(result['bookedSlots'] ?? []);
//       final allSlots = List<String>.from(result['allSlots'] ?? []);
//
//       String? selectedTime = state.selectedTime;
//       if (selectedTime != null && !availableSlots.contains(selectedTime)) {
//         selectedTime = null;
//       }
//
//       emit(state.copyWith(
//         isLoading: false,
//         availableSlots: availableSlots,
//         bookedSlots: bookedSlots,
//         allSlots: allSlots,
//         selectedTime: selectedTime,
//         selectedDate: event.date,
//         errorMessage: null,
//       ));
//
//       AppwriteLogger.success('Available slots loaded: ${availableSlots.length}');
//     } catch (e) {
//       AppwriteLogger.error('Error loading available slots', e);
//       emit(state.copyWith(
//         isLoading: false,
//         errorMessage: 'خطا در بارگذاری: $e',
//         availableSlots: [],
//         selectedTime: null,
//       ));
//     }
//   }
//
//   Future<void> _onLoadMonthlyAppointments(
//       LoadMonthlyAppointments event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.section('LOAD MONTHLY APPOINTMENTS');
//     AppwriteLogger.info('Month: ${event.month.year}-${event.month.month}');
//
//     try {
//       final jalaliMonth = Jalali.fromDateTime(event.month);
//       final persianYear = jalaliMonth.year;
//       final persianMonth = jalaliMonth.month;
//
//       AppwriteLogger.info('Persian Month: $persianYear-$persianMonth');
//
//       final result = await _appwrite.getMonthlyAppointments(
//         event.profileId,
//         persianYear,
//         persianMonth,
//       );
//
//       if (result.containsKey('error')) {
//         AppwriteLogger.warning('Error loading monthly appointments: ${result['error']}');
//         return;
//       }
//
//       final newGrouped = result['groupedByDate'] as Map<String, List<Document>>;
//
//       final mergedAppointments = Map<String, List<Document>>.from(state.monthlyAppointments);
//       final mergedDays = Set<String>.from(state.daysWithAppointments);
//
//       newGrouped.forEach((date, docs) {
//         if (mergedAppointments.containsKey(date)) {
//           final existingIds = mergedAppointments[date]!.map((d) => d.$id).toSet();
//           final newDocs = docs.where((d) => !existingIds.contains(d.$id)).toList();
//           mergedAppointments[date]!.addAll(newDocs);
//         } else {
//           mergedAppointments[date] = docs;
//           mergedDays.add(date);
//         }
//       });
//
//       emit(state.copyWith(
//         monthlyAppointments: mergedAppointments,
//         daysWithAppointments: mergedDays,
//       ));
//
//       AppwriteLogger.success('Monthly appointments loaded: ${result['total']} total');
//       AppwriteLogger.data('Total cached days: ${mergedDays.length}');
//     } catch (e) {
//       AppwriteLogger.error('Error loading monthly appointments', e);
//     }
//   }
//
//   Future<void> _onSelectDate(
//       SelectDate event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.ui('Date selected: ${_formatDate(event.date)}');
//
//     if (_formatDate(event.date) == _formatDate(state.selectedDate)) {
//       AppwriteLogger.debug('Same date selected, skipping reload');
//       return;
//     }
//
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
//     emit(state.copyWith(
//       selectedDate: event.date,
//       selectedTime: null,
//     ));
//   }
//
//   void _onSelectTime(
//       SelectTime event,
//       Emitter<AppointmentState> emit,
//       ) {
//     AppwriteLogger.ui('Time selected: ${event.time}');
//     emit(state.copyWith(selectedTime: event.time));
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
//     AppwriteLogger.ui('Month changed to: ${newMonth.month}/${newMonth.year}');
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
//     if (state.selectedTime == null) {
//       AppwriteLogger.warning('Cannot open form: No time selected');
//       return;
//     }
//     AppwriteLogger.ui('Opening form for time: ${state.selectedTime}');
//     emit(state.copyWith(showForm: true));
//   }
//
//   void _onCloseForm(
//       CloseForm event,
//       Emitter<AppointmentState> emit,
//       ) {
//     AppwriteLogger.ui('Closing form');
//     emit(state.copyWith(showForm: false));
//   }
//
//   Future<void> _onSubmitReservation(
//       SubmitReservation event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.section('SUBMIT RESERVATION');
//     AppwriteLogger.info('User: ${event.fullname}');
//     AppwriteLogger.info('Time: ${event.time}');
//
//     emit(state.copyWith(
//       isSubmitting: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     try {
//       final result = await _appwrite.createAppointment(
//         profileId: event.profileId,
//         fullname: event.fullname,
//         phone: event.phone,
//         date: event.date,
//         time: event.time,
//       );
//
//       if (result.containsKey('error')) {
//         AppwriteLogger.warning('Reservation failed: ${result['error']}');
//         emit(state.copyWith(
//           isSubmitting: false,
//           errorMessage: result['error'] as String,
//         ));
//         return;
//       }
//
//       AppwriteLogger.success('✅ Appointment created successfully!');
//
//       final appointmentData = result['appointment'] as Map<String, dynamic>;
//       final appointmentTime = appointmentData['appointment_time'] as String;
//       final appointmentDate = appointmentData['appointment_date_only'] as String;
//       final appointmentId = appointmentData['\$id'] as String;
//
//       final updatedBookedSlots = List<String>.from(state.bookedSlots)..add(appointmentTime);
//       final updatedAvailableSlots = state.allSlots
//           .where((slot) => !updatedBookedSlots.contains(slot))
//           .toList();
//
//       final updatedMonthlyAppointments = Map<String, List<Document>>.from(state.monthlyAppointments);
//
//       final newDoc = Document.fromMap({
//         '\$id': appointmentId,
//         '\$collectionId': 'appointments',
//         '\$databaseId': AppwriteService.databaseId,
//         '\$createdAt': DateTime.now().toIso8601String(),
//         '\$updatedAt': DateTime.now().toIso8601String(),
//         '\$permissions': [],
//         '\$sequence': 0,
//         'appointment_time': appointmentTime,
//         'appointment_date_only': appointmentDate,
//         'user_fullname': event.fullname,
//         'user_phone': event.phone,
//         'status': ['registered'],
//         'profile_id': event.profileId,
//       });
//
//       if (updatedMonthlyAppointments.containsKey(appointmentDate)) {
//         updatedMonthlyAppointments[appointmentDate]!.add(newDoc);
//       } else {
//         updatedMonthlyAppointments[appointmentDate] = [newDoc];
//       }
//
//       final updatedDaysWithAppointments = Set<String>.from(state.daysWithAppointments)
//         ..add(appointmentDate);
//
//       emit(state.copyWith(
//         isSubmitting: false,
//         availableSlots: updatedAvailableSlots,
//         bookedSlots: updatedBookedSlots,
//         monthlyAppointments: updatedMonthlyAppointments,
//         daysWithAppointments: updatedDaysWithAppointments,
//         selectedTime: null,
//         showForm: false,
//         successMessage: '✅ رزرو شما با موفقیت ثبت شد',
//       ));
//
//     } catch (e) {
//       AppwriteLogger.error('Reservation error', e);
//       emit(state.copyWith(
//         isSubmitting: false,
//         errorMessage: 'خطا در ثبت رزرو: $e',
//       ));
//     }
//   }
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
//
//   String _formatDate(DateTime date) {
//     final persianDate = Jalali.fromDateTime(date);
//     return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
//   }
// }
//
// // ============================================================
// // 5. Main App
// // ============================================================
// void main() {
//   AppwriteService().init();
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'سیستم رزرو',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         fontFamily: 'Vazir',
//         primarySwatch: Colors.orange,
//         useMaterial3: true,
//         scaffoldBackgroundColor: Colors.grey.shade50,
//       ),
//       home: BlocProvider(
//         create: (context) => AppointmentBloc(),
//         child: const MainScreen(profileId: '6a33caa40004140ee884'),
//       ),
//     );
//   }
// }
//
// // ============================================================
// // 6. Main Screen
// // ============================================================
// class MainScreen extends StatelessWidget {
//   final String profileId;
//
//   const MainScreen({Key? key, required this.profileId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('سیستم رزرو'),
//         centerTitle: true,
//         elevation: 0,
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Column(
//                 children: [
//                   Icon(Icons.calendar_today, size: 60, color: Colors.orange),
//                   SizedBox(height: 16),
//                   Text(
//                     'برای رزرو زمان کلیک کنید',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                   ),
//                   Text(
//                     'زمان مورد نظر خود را انتخاب کنید',
//                     style: TextStyle(fontSize: 13, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 40),
//             ElevatedButton.icon(
//               onPressed: () => _showAppointmentBottomSheet(context, profileId),
//               icon: const Icon(Icons.add),
//               label: const Text(
//                 'رزرو جدید',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.orange,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 elevation: 5,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showAppointmentBottomSheet(BuildContext context, String profileId) {
//     final bloc = context.read<AppointmentBloc>();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//       ),
//       builder: (context) {
//         return BlocProvider<AppointmentBloc>.value(
//           value: bloc,
//           child: AppointmentBottomSheet(profileId: profileId),
//         );
//       },
//     );
//   }
// }
//
// // ============================================================
// // 7. Appointment Bottom Sheet با Tab
// // ============================================================
// class AppointmentBottomSheet extends StatefulWidget {
//   final String profileId;
//   const AppointmentBottomSheet({Key? key, required this.profileId})
//       : super(key: key);
//
//   @override
//   State<AppointmentBottomSheet> createState() => _AppointmentBottomSheetState();
// }
//
// class _AppointmentBottomSheetState extends State<AppointmentBottomSheet>
//     with SingleTickerProviderStateMixin {
//   bool _isInitialized = false;
//   late TabController _tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_isInitialized) {
//         _isInitialized = true;
//         context.read<AppointmentBloc>().add(
//           AppointmentStarted(profileId: widget.profileId),
//         );
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<AppointmentBloc, AppointmentState>(
//       listener: (context, state) {
//         if (state.errorMessage != null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.errorMessage!),
//               backgroundColor: Colors.red,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetError());
//         }
//
//         if (state.successMessage != null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.successMessage!),
//               backgroundColor: Colors.green,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               duration: const Duration(seconds: 2),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetSuccess());
//         }
//       },
//       builder: (context, state) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.95,
//           minChildSize: 0.5,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return Column(
//               children: [
//                 Center(
//                   child: Padding(
//                     padding: const EdgeInsets.only(top: 8),
//                     child: Container(
//                       width: 50,
//                       height: 5,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[300],
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                 ),
//                 Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: TabBar(
//                     controller: _tabController,
//                     labelColor: Colors.white,
//                     unselectedLabelColor: Colors.grey.shade600,
//                     indicatorSize: TabBarIndicatorSize.tab, // مهم: اندازه indicator به اندازه کل تب
//                     indicator: BoxDecoration(
//                       color: Colors.orange,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     labelStyle: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                     unselectedLabelStyle: const TextStyle(
//                       fontWeight: FontWeight.normal,
//                       fontSize: 14,
//                     ),
//                     tabs: const [
//                       Tab(text: 'رزرو جدید'),
//                       Tab(text: 'جستجوی رزرو'),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: TabBarView(
//                     controller: _tabController,
//                     children: [
//                       _AppointmentBottomSheetContent(
//                         profileId: widget.profileId,
//                       ),
//                       _SearchAppointmentContent(
//                         profileId: widget.profileId,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// // ============================================================
// // 8. Search Appointment Tab
// // ============================================================
// class _SearchAppointmentContent extends StatefulWidget {
//   final String profileId;
//
//   const _SearchAppointmentContent({
//     required this.profileId,
//   });
//
//   @override
//   State<_SearchAppointmentContent> createState() => _SearchAppointmentContentState();
// }
//
// class _SearchAppointmentContentState extends State<_SearchAppointmentContent> {
//   final TextEditingController _phoneController = TextEditingController();
//   List<Document> _searchResults = [];
//   bool _isSearching = false;
//   String? _searchError;
//   final AppwriteService _appwrite = AppwriteService();
//   final ScrollController _innerScrollController = ScrollController();
//
//   @override
//   void dispose() {
//     _phoneController.dispose();
//     _innerScrollController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _searchAppointments() async {
//     final phone = _phoneController.text.trim();
//     if (phone.isEmpty) {
//       setState(() {
//         _searchError = 'لطفاً شماره تلفن را وارد کنید';
//         _searchResults = [];
//       });
//       return;
//     }
//
//     setState(() {
//       _isSearching = true;
//       _searchError = null;
//       _searchResults = [];
//     });
//
//     try {
//       final result = await _appwrite.databases.listDocuments(
//         databaseId: AppwriteService.databaseId,
//         collectionId: AppwriteService.appointmentsCollection,
//         queries: [
//           Query.equal('profile_id', widget.profileId),
//           Query.equal('user_phone', phone),
//           Query.orderDesc('appointment_date_only'),
//           Query.orderDesc('appointment_time'),
//           Query.limit(100),
//         ],
//       );
//
//       final filteredDocs = result.documents.where((doc) {
//         final status = doc.data['status'];
//         if (status is List) {
//           return status.contains('registered') || status.contains('confirmed');
//         }
//         if (status is String) {
//           return status == 'registered' || status == 'confirmed';
//         }
//         return false;
//       }).toList();
//
//       setState(() {
//         _searchResults = filteredDocs;
//         _isSearching = false;
//         if (filteredDocs.isEmpty) {
//           _searchError = 'هیچ رزروی برای این شماره پیدا نشد';
//         }
//       });
//
//     } catch (e) {
//       setState(() {
//         _isSearching = false;
//         _searchError = 'خطا در جستجو: $e';
//       });
//     }
//   }
//
//   String _formatDateForDisplay(String dateString) {
//     try {
//       final parts = dateString.split('-');
//       if (parts.length == 3) {
//         final year = int.parse(parts[0]);
//         final month = int.parse(parts[1]);
//         final day = int.parse(parts[2]);
//         final monthNames = [
//           'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
//           'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
//         ];
//         return '${day} ${monthNames[month - 1]} ${year}';
//       }
//       return dateString;
//     } catch (e) {
//       return dateString;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       controller: _innerScrollController,
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'جستجوی رزرو با شماره تلفن',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'شماره تلفن خود را وارد کنید تا رزروهای شما نمایش داده شود',
//             style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//           ),
//           const SizedBox(height: 20),
//
//           Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: _phoneController,
//                   keyboardType: TextInputType.phone,
//                   decoration: InputDecoration(
//                     hintText: 'مثال: 09123456789',
//                     prefixIcon: const Icon(Icons.search, color: Colors.orange),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(color: Colors.grey.shade300),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(color: Colors.grey.shade300),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: const BorderSide(color: Colors.orange, width: 2),
//                     ),
//                     filled: true,
//                     fillColor: Colors.white,
//                   ),
//                   onSubmitted: (_) => _searchAppointments(),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               ElevatedButton(
//                 onPressed: _isSearching ? null : _searchAppointments,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isSearching
//                     ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 )
//                     : const Text('جستجو'),
//               ),
//             ],
//           ),
//
//           if (_searchError != null && _searchResults.isEmpty) ...[
//             const SizedBox(height: 20),
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade50,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Column(
//                 children: [
//                   Icon(
//                     _searchError!.contains('پیدا نشد')
//                         ? Icons.search_off
//                         : Icons.error_outline,
//                     size: 40,
//                     color: _searchError!.contains('پیدا نشد')
//                         ? Colors.grey.shade400
//                         : Colors.red,
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     _searchError!,
//                     style: TextStyle(
//                       color: _searchError!.contains('پیدا نشد')
//                           ? Colors.grey.shade600
//                           : Colors.red,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//
//           if (_searchResults.isNotEmpty) ...[
//             const SizedBox(height: 20),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'تعداد رزروها: ${_searchResults.length}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: Colors.orange,
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () {
//                       setState(() {
//                         _searchResults = [];
//                         _searchError = null;
//                         _phoneController.clear();
//                       });
//                     },
//                     child: const Text('پاک کردن'),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//             ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: _searchResults.length,
//               separatorBuilder: (context, index) => const Divider(height: 2),
//               itemBuilder: (context, index) {
//                 final doc = _searchResults[index];
//                 final data = doc.data;
//                 final date = data['appointment_date_only'] ?? '';
//                 final time = data['appointment_time'] ?? '';
//                 final fullname = data['user_fullname'] ?? '';
//                 final phone = data['user_phone'] ?? '';
//                 final status = data['status'] is List
//                     ? (data['status'] as List).join(', ')
//                     : data['status'] ?? '';
//
//                 return Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: Colors.grey.shade200),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             _formatDateForDisplay(date),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.orange,
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: status.contains('confirmed')
//                                   ? Colors.green.shade100
//                                   : Colors.blue.shade100,
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Text(
//                               status.contains('confirmed') ? 'تایید شده' : 'ثبت شده',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: status.contains('confirmed')
//                                     ? Colors.green.shade700
//                                     : Colors.blue.shade700,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           const Icon(Icons.person_outline, size: 16, color: Colors.grey),
//                           const SizedBox(width: 6),
//                           Text(
//                             fullname,
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                           const SizedBox(width: 16),
//                           const Icon(Icons.phone, size: 16, color: Colors.grey),
//                           const SizedBox(width: 6),
//                           Text(
//                             phone,
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 4),
//                       Row(
//                         children: [
//                           const Icon(Icons.access_time, size: 16, color: Colors.grey),
//                           const SizedBox(width: 6),
//                           Text(
//                             'ساعت: $time',
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
//
// // ============================================================
// // 9. Appointment Bottom Sheet Content (تب اول - رزرو جدید)
// // ============================================================
// class _AppointmentBottomSheetContent extends StatefulWidget {
//   final String profileId;
//
//   const _AppointmentBottomSheetContent({
//     required this.profileId,
//   });
//
//   @override
//   State<_AppointmentBottomSheetContent> createState() =>
//       _AppointmentBottomSheetContentState();
// }
//
//
// class _AppointmentBottomSheetContentState
//     extends State<_AppointmentBottomSheetContent> {
//   final fullnameController = TextEditingController();
//   final phoneController = TextEditingController();
//   late PageController _pageController;
//   int _currentPage = 0;
//   Jalali? _currentDisplayMonth;
//   final ScrollController _innerScrollController = ScrollController();
//
//   // =============== متد اسکرول به پایین ===============
//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_innerScrollController.hasClients) {
//         _innerScrollController.animateTo(
//           _innerScrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 500),
//           curve: Curves.easeInOut,
//         );
//       }
//     });
//   }
//
//   // =============== متد اسکرول به بالا ===============
//   void _scrollToTop() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_innerScrollController.hasClients) {
//         _innerScrollController.animateTo(
//           0,
//           duration: const Duration(milliseconds: 400),
//           curve: Curves.easeInOut,
//         );
//       }
//     });
//   }
//
//   // =============== متد اسکرول به یک ویجت خاص ===============
//   void _scrollToWidget(GlobalKey widgetKey) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_innerScrollController.hasClients) {
//         final RenderBox? renderBox = widgetKey.currentContext?.findRenderObject() as RenderBox?;
//         if (renderBox != null) {
//           final position = renderBox.localToGlobal(Offset.zero).dy;
//           _innerScrollController.animateTo(
//             position - 100, // 100 برای فاصله از بالای صفحه
//             duration: const Duration(milliseconds: 500),
//             curve: Curves.easeInOut,
//           );
//         }
//       }
//     });
//   }
//
//
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//     final now = Jalali.now();
//     final initialPage = (now.year - 1304) * 12 + (now.month - 1);
//     _currentPage = initialPage;
//     _currentDisplayMonth = now;
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _pageController.jumpToPage(initialPage);
//     });
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     _innerScrollController.dispose();
//     fullnameController.dispose();
//     phoneController.dispose();
//     super.dispose();
//   }
//
//   Jalali _getDateFromPage(int page) {
//     int year = 1304 + (page ~/ 12);
//     int month = (page % 12) + 1;
//     return Jalali(year, month, 1);
//   }
//
//   bool _isCurrentMonth(Jalali date) {
//     final now = Jalali.now();
//     return date.year == now.year && date.month == now.month;
//   }
//
//   String _formatDate(DateTime date) {
//     final persianDate = Jalali.fromDateTime(date);
//     return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<AppointmentBloc, AppointmentState>(
//       builder: (context, state) {
//         return SingleChildScrollView(
//           controller: _innerScrollController,
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _buildCalendarWithCustomControls(context, state),
//               const SizedBox(height: 20),
//               _buildSelectedDayInfo(context, state),
//               const SizedBox(height: 20),
//               if (state.selectedDate != null) ...[
//                 _buildTimeSlots(context, state),
//                 const SizedBox(height: 20),
//               ],
//               _buildBottomButton(context, state),
//               if (state.showForm) ...[
//                 const SizedBox(height: 20),
//                 const Divider(thickness: 2),
//                 const SizedBox(height: 20),
//                 _buildReservationForm(context, widget.profileId, state),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildCalendarWithCustomControls(BuildContext context, AppointmentState state) {
//     Map<DateTime, List<dynamic>> events = {};
//     final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
//
//     state.monthlyAppointments.forEach((dateString, documents) {
//       final parts = dateString.split('-');
//       if (parts.length == 3) {
//         final year = int.parse(parts[0]);
//         final month = int.parse(parts[1]);
//         final day = int.parse(parts[2]);
//         final jalaliDate = Jalali(year, month, day);
//         final gregorianDate = jalaliDate.toDateTime();
//         events[gregorianDate] = documents.map((doc) => doc.data).toList();
//       }
//     });
//
//     return Column(
//       children: [
//         _buildCustomHeader(context, state),
//         const SizedBox(height: 8),
//         _buildCustomDaysOfWeek(),
//         SizedBox(
//           height: 350,
//           child: PageView.builder(
//             controller: _pageController,
//             onPageChanged: (int page) {
//               setState(() {
//                 _currentPage = page;
//                 _currentDisplayMonth = _getDateFromPage(page);
//               });
//               final jalaliDate = _getDateFromPage(page);
//               final gregorianDate = jalaliDate.toDateTime();
//               final bloc = context.read<AppointmentBloc>();
//               bloc.add(LoadMonthlyAppointments(
//                 profileId: widget.profileId,
//                 month: gregorianDate,
//               ));
//             },
//             itemCount: 2400,
//             itemBuilder: (context, index) {
//               int year = 1304 + (index ~/ 12);
//               int month = (index % 12) + 1;
//               Jalali firstDayOfMonth = Jalali(year, month, 1);
//               int daysInMonth = firstDayOfMonth.monthLength;
//               int startingWeekday = firstDayOfMonth.weekDay;
//               return _buildGridView(
//                 context, state, year, month, daysInMonth, startingWeekday, events, totalCapacity,
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildCustomHeader(BuildContext context, AppointmentState state) {
//     final now = Jalali.now();
//     final currentDisplay = _currentDisplayMonth ?? now;
//     final List<String> monthNames = [
//       'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
//       'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
//     ];
//     final bool isCurrentMonth = _isCurrentMonth(currentDisplay);
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Opacity(
//             opacity: isCurrentMonth ? 0.3 : 1.0,
//             child: IconButton(
//               icon: const Icon(Icons.chevron_left, color: Colors.orange),
//               onPressed: isCurrentMonth ? null : () {
//                 if (_currentPage > 0) {
//                   _pageController.previousPage(
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.ease,
//                   );
//                 }
//               },
//             ),
//           ),
//           Text(
//             '${monthNames[currentDisplay.month - 1]} ${currentDisplay.year}',
//             style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
//           ),
//           IconButton(
//             icon: const Icon(Icons.chevron_right, color: Colors.orange),
//             onPressed: () {
//               _pageController.nextPage(
//                 duration: const Duration(milliseconds: 300),
//                 curve: Curves.ease,
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCustomDaysOfWeek() {
//     const daysOfWeek = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: List.generate(7, (index) {
//         final fridayColor = daysOfWeek[index] == 'جمعه' ? Colors.red : null;
//         return Container(
//           padding: const EdgeInsets.symmetric(vertical: 5.0),
//           child: Center(
//             child: Text(
//               daysOfWeek[index],
//               style: TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.bold,
//                 color: fridayColor ?? Colors.grey,
//               ),
//             ),
//           ),
//         );
//       }),
//     );
//   }
//
//   Widget _buildGridView(
//       BuildContext context,
//       AppointmentState state,
//       int year,
//       int month,
//       int daysInMonth,
//       int startingWeekday,
//       Map<DateTime, List<dynamic>> events,
//       int totalCapacity,
//       ) {
//     return GridView.builder(
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 7,
//         mainAxisSpacing: 5,
//         mainAxisExtent: 50,
//       ),
//       itemCount: daysInMonth + (startingWeekday - 1),
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemBuilder: (context, index) {
//         if (index < startingWeekday - 1) {
//           return Container();
//         } else {
//           int day = index - (startingWeekday - 2);
//           if (day > daysInMonth) {
//             day = daysInMonth;
//           }
//           Jalali date = Jalali(year, month, day);
//           DateTime gregorianDate = date.toDateTime();
//
//           bool isSelected = _isSameDate(gregorianDate, state.selectedDate);
//           bool isToday = _isToday(gregorianDate);
//           final eventsForDay = events[gregorianDate] ?? [];
//           final count = eventsForDay.length;
//           final hasAppointment = count > 0;
//
//           Color? bgColor;
//           Color textColor = Colors.black87;
//
//           if (isSelected) {
//             bgColor = Colors.orange;
//             textColor = Colors.white;
//           } else if (isToday) {
//             bgColor = Colors.orange.shade50;
//             textColor = Colors.orange;
//           } else if (date.weekDay == 7) {
//             textColor = Colors.red;
//           } else if (count >= totalCapacity) {
//             bgColor = Colors.red.shade50;
//             textColor = Colors.red.shade700;
//           } else if (count >= totalCapacity * 0.7) {
//             bgColor = Colors.deepOrange.shade50;
//             textColor = Colors.deepOrange.shade700;
//           } else if (count >= totalCapacity * 0.4) {
//             bgColor = Colors.orange.shade50;
//             textColor = Colors.orange.shade700;
//           } else if (count > 0) {
//             bgColor = Colors.green.shade50;
//             textColor = Colors.green.shade700;
//           }
//
//           return GestureDetector(
//             onTap: () {
//               final bloc = context.read<AppointmentBloc>();
//               bloc.add(SelectDate(
//                 gregorianDate,
//                 profileId: widget.profileId,
//               ));
//               bloc.add(LoadAvailableSlots(
//                 profileId: widget.profileId,
//                 date: gregorianDate,
//               ));
//             },
//             child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: bgColor,
//                     border: isSelected ? Border.all(color: Colors.orange, width: 3) : null,
//                   ),
//                   child: Center(
//                     child: Text(
//                       '${date.day}',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
//                         color: textColor,
//                       ),
//                     ),
//                   ),
//                 ),
//                 if (hasAppointment)
//                   Positioned(
//                     top: -9,
//                     right: -5,
//                     child: Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: count >= totalCapacity
//                             ? Colors.red
//                             : count >= totalCapacity * 0.7
//                             ? Colors.deepOrange
//                             : count >= totalCapacity * 0.4
//                             ? Colors.orange
//                             : Colors.green,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             spreadRadius: 2,
//                             blurRadius: 4,
//                           ),
//                         ],
//                       ),
//                       constraints: const BoxConstraints(
//                         minWidth: 22,
//                         minHeight: 22,
//                       ),
//                       child: Center(
//                         child: Text(
//                           count.toString(),
//                           style: const TextStyle(
//                             fontSize: 11,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         }
//       },
//     );
//   }
//
//   bool _isSameDate(DateTime date1, DateTime date2) {
//     return date1.year == date2.year &&
//         date1.month == date2.month &&
//         date1.day == date2.day;
//   }
//
//   bool _isToday(DateTime date) {
//     final now = DateTime.now();
//     return _isSameDate(date, now);
//   }
//
//   Widget _buildSelectedDayInfo(BuildContext context, AppointmentState state) {
//     final dateString = _formatDate(state.selectedDate);
//     final appointmentCount = state.monthlyAppointments[dateString]?.length ?? 0;
//     final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
//
//     if (appointmentCount == 0) {
//       return Container();
//     }
//
//     String status;
//     Color statusColor;
//     IconData statusIcon;
//
//     if (appointmentCount >= totalCapacity) {
//       status = 'کاملاً پر';
//       statusColor = Colors.red;
//       statusIcon = Icons.block;
//     } else if (appointmentCount >= totalCapacity * 0.7) {
//       status = 'تقریباً پر';
//       statusColor = Colors.deepOrange;
//       statusIcon = Icons.warning;
//     } else if (appointmentCount >= totalCapacity * 0.4) {
//       status = 'نیمه‌پر';
//       statusColor = Colors.orange;
//       statusIcon = Icons.hourglass_top;
//     } else {
//       status = 'دارای ظرفیت';
//       statusColor = Colors.green;
//       statusIcon = Icons.check_circle;
//     }
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: statusColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: statusColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Icon(statusIcon, color: statusColor, size: 20),
//               const SizedBox(width: 8),
//               Text(
//                 'وضعیت روز: $status',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: statusColor,
//                 ),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             decoration: BoxDecoration(
//               color: statusColor,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               '$appointmentCount از $totalCapacity',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTimeSlots(BuildContext context, AppointmentState state) {
//     if (state.isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(20),
//           child: CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
//           ),
//         ),
//       );
//     }
//
//     if (state.availableSlots.isEmpty) {
//       final dateString = _formatDate(state.selectedDate);
//       final appointmentCount = state.monthlyAppointments[dateString]?.length ?? 0;
//       final totalSlots = state.allSlots.length;
//
//       String message;
//       Color iconColor;
//       IconData iconData;
//
//       if (appointmentCount >= totalSlots && totalSlots > 0) {
//         message = '⛔ روز مورد نظر کاملاً پر شده است';
//         iconColor = Colors.red;
//         iconData = Icons.block;
//       } else if (state.errorMessage != null) {
//         message = state.errorMessage!;
//         iconColor = Colors.orange;
//         iconData = Icons.warning;
//       } else {
//         message = 'هیچ زمانی برای این روز موجود نیست';
//         iconColor = Colors.grey.shade400;
//         iconData = Icons.access_time;
//       }
//
//       return Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: message.contains('پر شده') ? Colors.red.shade50 : Colors.grey.shade50,
//           borderRadius: BorderRadius.circular(12),
//           border: message.contains('پر شده') ? Border.all(color: Colors.red.shade200) : null,
//         ),
//         child: Column(
//           children: [
//             Icon(iconData, size: 40, color: iconColor),
//             const SizedBox(height: 10),
//             Text(
//               message,
//               style: TextStyle(
//                 color: iconColor,
//                 fontWeight: message.contains('پر شده') ? FontWeight.bold : FontWeight.normal,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             if (appointmentCount > 0)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'تعداد رزروها: $appointmentCount از $totalSlots',
//                   style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                 ),
//               ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text('زمان‌های خالی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 color: Colors.green.shade50,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.green.shade200),
//               ),
//               child: Text(
//                 '${state.availableSlots.length} زمان موجود',
//                 style: TextStyle(fontSize: 13, color: Colors.green.shade700, fontWeight: FontWeight.bold),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: state.availableSlots.map((time) {
//             final isSelected = state.selectedTime == time;
//             return GestureDetector(
//               onTap: () => context.read<AppointmentBloc>().add(SelectTime(time)),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                 decoration: BoxDecoration(
//                   gradient: isSelected
//                       ? const LinearGradient(
//                     colors: [Colors.orange, Colors.orangeAccent],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   )
//                       : null,
//                   color: isSelected ? null : Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: isSelected ? Colors.orange : Colors.grey.shade300, width: 2),
//                   boxShadow: isSelected
//                       ? [BoxShadow(color: Colors.orange.withOpacity(0.3), spreadRadius: 2, blurRadius: 8)]
//                       : null,
//                 ),
//                 child: Text(
//                   time,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                     color: isSelected ? Colors.white : Colors.black87,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBottomButton(BuildContext context, AppointmentState state) {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: state.isSubmitting || state.selectedTime == null
//             ? null
//             : () {
//           // =============== اسکرول به پایین ===============
//           _scrollToBottom();
//           context.read<AppointmentBloc>().add(OpenForm());
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: state.selectedTime == null ? Colors.grey : Colors.orange,
//           foregroundColor: Colors.white,
//           padding: const EdgeInsets.symmetric(vertical: 16),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           elevation: 0,
//         ),
//         child: state.isSubmitting
//             ? const SizedBox(
//           height: 20,
//           width: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//           ),
//         )
//             : Text(
//           state.selectedTime == null ? 'ابتدا زمان را انتخاب کنید' : 'ثبت رزرو',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }
//   Widget _buildReservationForm(BuildContext context, String profileId, AppointmentState state) {
//     // =============== کلید برای شناسایی فرم ===============
//     final GlobalKey _formKey = GlobalKey();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(Icons.person_outline, color: Colors.orange.shade400),
//             const SizedBox(width: 8),
//             const Text('اطلاعات شما', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           ],
//         ),
//         const SizedBox(height: 16),
//         Container(
//           key: _formKey, // اضافه کردن کلید به فرم
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             color: Colors.orange.shade50,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: Colors.orange.shade200),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.access_time, color: Colors.orange, size: 20),
//               const SizedBox(width: 8),
//               Text(
//                 'زمان انتخابی: ${_formatDate(state.selectedDate)} ${state.selectedTime ?? ''}',
//                 style: const TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//         TextField(
//           controller: fullnameController,
//           decoration: InputDecoration(
//             labelText: 'نام و نام خانوادگی',
//             hintText: 'مثال: علی رضایی',
//             prefixIcon: const Icon(Icons.person_outline),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.orange, width: 2),
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         TextField(
//           controller: phoneController,
//           keyboardType: TextInputType.phone,
//           decoration: InputDecoration(
//             labelText: 'شماره تماس',
//             hintText: 'مثال: 09123456789',
//             prefixIcon: const Icon(Icons.phone_outlined),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.orange, width: 2),
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: state.isSubmitting
//                     ? null
//                     : () {
//                   // =============== اسکرول به بالا ===============
//                   _scrollToTop();
//                   context.read<AppointmentBloc>().add(CloseForm());
//                 },
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   side: BorderSide(color: Colors.grey.shade400),
//                 ),
//                 child: const Text('بازگشت'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: ElevatedButton(
//                 onPressed: state.isSubmitting
//                     ? null
//                     : () {
//                   if (fullnameController.text.trim().isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('لطفاً نام و نام خانوادگی را وارد کنید'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//                   if (phoneController.text.trim().isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('لطفاً شماره تماس را وارد کنید'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//                   // =============== اسکرول به بالا بعد از ثبت ===============
//                   _scrollToTop();
//                   context.read<AppointmentBloc>().add(
//                     SubmitReservation(
//                       profileId: profileId,
//                       fullname: fullnameController.text.trim(),
//                       phone: phoneController.text.trim(),
//                       date: _formatDate(state.selectedDate),
//                       time: state.selectedTime!,
//                     ),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   elevation: 0,
//                 ),
//                 child: state.isSubmitting
//                     ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 )
//                     : const Text('ثبت نهایی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }

// import 'package:appwrite/appwrite.dart';
// import 'package:appwrite/models.dart' show Document, Query, ID;
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'package:shamsi_date/shamsi_date.dart';
// import 'package:jalali_table_calendar_plus/jalali_table_calendar_plus.dart';
//
// // ============================================================
// // 0. Logger Utility
// // ============================================================
// class AppwriteLogger {
//   static const String tag = '🔵 APPWRITE';
//
//   static void info(String message) {
//     print('$tag 📘 INFO: $message');
//   }
//
//   static void success(String message) {
//     print('$tag ✅ SUCCESS: $message');
//   }
//
//   static void error(String message, [dynamic error]) {
//     print('$tag ❌ ERROR: $message');
//     if (error != null) {
//       print('$tag ❌ DETAILS: $error');
//     }
//   }
//
//   static void warning(String message) {
//     print('$tag ⚠️ WARNING: $message');
//   }
//
//   static void debug(String message) {
//     print('$tag 🔍 DEBUG: $message');
//   }
//
//   static void data(String message) {
//     print('$tag 📊 DATA: $message');
//   }
//
//   static void ui(String message) {
//     print('$tag 🎨 UI: $message');
//   }
//
//   static void timer(String message) {
//     print('$tag ⏱️ TIMER: $message');
//   }
//
//   static void section(String title) {
//     print('$tag ${'=' * 60}');
//     print('$tag 📌 $title');
//     print('$tag ${'=' * 60}');
//   }
// }
//
// // ============================================================
// // 1. Appwrite Service
// // ============================================================
// class AppwriteService {
//   static final AppwriteService _instance = AppwriteService._internal();
//   factory AppwriteService() => _instance;
//   AppwriteService._internal();
//
//   late Client client;
//   late Databases databases;
//
//   static const String databaseId = '6a33c3d8002c94b1221a';
//   static const String appointmentsCollection = 'appointments';
//   static const String profilesCollection = 'profiles';
//
//   void init() {
//     AppwriteLogger.section('INITIALIZING APPWRITE SERVICE');
//
//     try {
//       client = Client()
//           .setEndpoint('https://p.tmapp.ir/v1')
//           .setProject('6a33c3ab002a69762b8d')
//           .setSelfSigned(status: true);
//
//       databases = Databases(client);
//
//       AppwriteLogger.success('Appwrite client initialized successfully');
//     } catch (e) {
//       AppwriteLogger.error('Failed to initialize Appwrite client', e);
//       rethrow;
//     }
//   }
//
//   Future<Document> getProfile(String profileId) async {
//     AppwriteLogger.section('GET PROFILE');
//     AppwriteLogger.info('Fetching profile with ID: $profileId');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//       final result = await databases.getDocument(
//         databaseId: databaseId,
//         collectionId: profilesCollection,
//         documentId: profileId,
//       );
//       stopwatch.stop();
//       AppwriteLogger.timer('Profile fetch completed in ${stopwatch.elapsedMilliseconds}ms');
//       AppwriteLogger.success('Profile retrieved successfully');
//       return result;
//     } catch (e) {
//       AppwriteLogger.error('Failed to fetch profile for ID: $profileId', e);
//       throw Exception('خطا در دریافت پروفایل: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>> getMonthlyAppointments(
//       String profileId,
//       int year,
//       int month,
//       ) async {
//     AppwriteLogger.section('GET MONTHLY APPOINTMENTS');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Year: $year, Month: $month');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final jalaliMonth = Jalali(year, month, 1);
//       final daysInMonth = jalaliMonth.monthLength;
//
//       final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
//       final endDate = '$year-${month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';
//
//       List<Document> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.greaterThanEqual('appointment_date_only', startDate),
//           Query.lessThanEqual('appointment_date_only', endDate),
//           Query.orderAsc('appointment_date_only'),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: appointmentsCollection,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') || status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       final Map<String, List<Document>> groupedByDate = {};
//       for (var doc in allDocuments) {
//         final date = doc.data['appointment_date_only'] as String;
//         if (!groupedByDate.containsKey(date)) {
//           groupedByDate[date] = [];
//         }
//         groupedByDate[date]!.add(doc);
//       }
//
//       stopwatch.stop();
//       AppwriteLogger.success('Monthly appointments loaded: ${allDocuments.length} total');
//       return {
//         'appointments': allDocuments,
//         'groupedByDate': groupedByDate,
//         'total': allDocuments.length,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to get monthly appointments', e);
//       return {'error': 'خطا در دریافت رزروهای ماه: $e'};
//     }
//   }
//
//   Future<List<Document>> getAppointmentsForDate(
//       String profileId,
//       String date,
//       ) async {
//     AppwriteLogger.section('GET APPOINTMENTS FOR DATE');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Date: $date');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       List<Document> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.equal('appointment_date_only', date),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: appointmentsCollection,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') || status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       stopwatch.stop();
//       AppwriteLogger.success('Total appointments for date: ${allDocuments.length}');
//       return allDocuments;
//     } catch (e) {
//       AppwriteLogger.error('Failed to fetch appointments for date: $date', e);
//       throw Exception('خطا در دریافت رزروها: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>> getAvailableSlots(
//       String profileId,
//       String date,
//       ) async {
//     AppwriteLogger.section('GET AVAILABLE SLOTS');
//     AppwriteLogger.info('Profile ID: $profileId');
//     AppwriteLogger.info('Date: $date');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final profile = await getProfile(profileId);
//       if (!profile.data['is_active_reserve']) {
//         return {'error': 'سیستم رزرو غیرفعال است'};
//       }
//
//       final dateTime = DateTime.parse(date);
//       final dayName = getDayName(dateTime);
//       final workDays = List<String>.from(profile.data['work_days'] ?? []);
//       if (!workDays.contains(dayName)) {
//         return {'error': 'این روز تعطیل است'};
//       }
//
//       final appointments = await getAppointmentsForDate(profileId, date);
//
//       final startTime = profile.data['work_start_time'] ?? '09:00';
//       final endTime = profile.data['work_end_time'] ?? '18:00';
//
//       dynamic slotDurationDynamic = profile.data['slot_duration'] ?? 1;
//       int slotDuration;
//       if (slotDurationDynamic is String) {
//         slotDuration = int.tryParse(slotDurationDynamic) ?? 1;
//       } else if (slotDurationDynamic is int) {
//         slotDuration = slotDurationDynamic;
//       } else {
//         slotDuration = 1;
//       }
//
//       final allSlots = generateTimeSlots(startTime, endTime, slotDuration);
//       final bookedSlots = appointments.map((doc) => doc.data['appointment_time'] as String).toList();
//       final availableSlots = allSlots.where((slot) => !bookedSlots.contains(slot)).toList();
//
//       stopwatch.stop();
//       AppwriteLogger.success('Available slots: ${availableSlots.length}');
//
//       return {
//         'availableSlots': availableSlots,
//         'allSlots': allSlots,
//         'bookedSlots': bookedSlots,
//         'workStart': startTime,
//         'workEnd': endTime,
//         'slotDuration': slotDuration,
//         'profile': profile.data,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to get available slots', e);
//       return {'error': 'خطا: $e'};
//     }
//   }
//
//   Future<Map<String, dynamic>> createAppointment({
//     required String profileId,
//     required String fullname,
//     required String phone,
//     required String date,
//     required String time,
//   }) async {
//     AppwriteLogger.section('CREATE APPOINTMENT');
//     AppwriteLogger.info('User: $fullname, Phone: $phone');
//     AppwriteLogger.info('Date: $date, Time: $time');
//
//     try {
//       final stopwatch = Stopwatch()..start();
//
//       final availability = await getAvailableSlots(profileId, date);
//       if (availability.containsKey('error')) {
//         return {'error': availability['error']};
//       }
//
//       final availableSlots = List<String>.from(availability['availableSlots'] ?? []);
//       if (!availableSlots.contains(time)) {
//         return {'error': 'این زمان قبلاً رزرو شده است'};
//       }
//
//       final dateTime = DateTime.parse('$date $time:00.000Z');
//       final appointment = await databases.createDocument(
//         databaseId: databaseId,
//         collectionId: appointmentsCollection,
//         documentId: ID.unique(),
//         data: {
//           'profile_id': profileId,
//           'user_fullname': fullname,
//           'user_phone': phone,
//           'appointment_date': dateTime.toIso8601String(),
//           'appointment_date_only': date,
//           'appointment_time': time,
//           'status': ['registered'],
//         },
//       );
//
//       stopwatch.stop();
//       AppwriteLogger.success('✅ Appointment created successfully!');
//       AppwriteLogger.data('Appointment ID: ${appointment.$id}');
//
//       return {
//         'success': true,
//         'appointment': appointment.data,
//       };
//     } catch (e) {
//       AppwriteLogger.error('Failed to create appointment', e);
//       return {'error': 'خطا در ثبت رزرو: $e'};
//     }
//   }
//
//   String getDayName(DateTime date) {
//     const days = ['saturday', 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday'];
//     return days[date.weekday % 7];
//   }
//
//   List<String> generateTimeSlots(String startTime, String endTime, int slotDuration) {
//     final slots = <String>[];
//     final startMinutes = parseTimeToMinutes(startTime);
//     final endMinutes = parseTimeToMinutes(endTime);
//
//     int current = startMinutes;
//     while (current < endMinutes) {
//       final hours = current ~/ 60;
//       final minutes = current % 60;
//       final timeString = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
//       slots.add(timeString);
//       current += slotDuration * 60;
//     }
//     return slots;
//   }
//
//   int parseTimeToMinutes(String time) {
//     final parts = time.split(':');
//     return int.parse(parts[0]) * 60 + int.parse(parts[1]);
//   }
// }
//
// // ============================================================
// // 2. BLoC Events
// // ============================================================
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
//   const SelectDate(this.date);
//   @override
//   List<Object?> get props => [date];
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
// // ============================================================
// // 3. BLoC State
// // ============================================================
// class AppointmentState extends Equatable {
//   final DateTime currentMonth;
//   final DateTime selectedDate;
//   final String? selectedTime;
//   final List<String> availableSlots;
//   final List<String> bookedSlots;
//   final List<String> allSlots;
//   final Map<String, List<Document>> monthlyAppointments;
//   final Set<String> daysWithAppointments;
//   final bool isLoading;
//   final bool isSubmitting;
//   final bool showForm;
//   final String? errorMessage;
//   final String? successMessage;
//
//   const AppointmentState({
//     required this.currentMonth,
//     required this.selectedDate,
//     this.selectedTime,
//     this.availableSlots = const [],
//     this.bookedSlots = const [],
//     this.allSlots = const [],
//     this.monthlyAppointments = const {},
//     this.daysWithAppointments = const {},
//     this.isLoading = false,
//     this.isSubmitting = false,
//     this.showForm = false,
//     this.errorMessage,
//     this.successMessage,
//   });
//
//   factory AppointmentState.initial() {
//     return AppointmentState(
//       currentMonth: DateTime.now(),
//       selectedDate: DateTime.now(),
//       selectedTime: null,
//       availableSlots: const [],
//       bookedSlots: const [],
//       allSlots: const [],
//       monthlyAppointments: const {},
//       daysWithAppointments: const {},
//       isLoading: false,
//       isSubmitting: false,
//       showForm: false,
//       errorMessage: null,
//       successMessage: null,
//     );
//   }
//
//   AppointmentState copyWith({
//     DateTime? currentMonth,
//     DateTime? selectedDate,
//     String? selectedTime,
//     List<String>? availableSlots,
//     List<String>? bookedSlots,
//     List<String>? allSlots,
//     Map<String, List<Document>>? monthlyAppointments,
//     Set<String>? daysWithAppointments,
//     bool? isLoading,
//     bool? isSubmitting,
//     bool? showForm,
//     String? errorMessage,
//     String? successMessage,
//     bool clearError = false,
//     bool clearSuccess = false,
//   }) {
//     return AppointmentState(
//       currentMonth: currentMonth ?? this.currentMonth,
//       selectedDate: selectedDate ?? this.selectedDate,
//       selectedTime: selectedTime ?? this.selectedTime,
//       availableSlots: availableSlots ?? this.availableSlots,
//       bookedSlots: bookedSlots ?? this.bookedSlots,
//       allSlots: allSlots ?? this.allSlots,
//       monthlyAppointments: monthlyAppointments ?? this.monthlyAppointments,
//       daysWithAppointments: daysWithAppointments ?? this.daysWithAppointments,
//       isLoading: isLoading ?? this.isLoading,
//       isSubmitting: isSubmitting ?? this.isSubmitting,
//       showForm: showForm ?? this.showForm,
//       errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
//       successMessage: clearSuccess ? null : successMessage ?? this.successMessage,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     currentMonth,
//     selectedDate,
//     selectedTime,
//     availableSlots,
//     bookedSlots,
//     allSlots,
//     monthlyAppointments,
//     daysWithAppointments,
//     isLoading,
//     isSubmitting,
//     showForm,
//     errorMessage,
//     successMessage,
//   ];
// }
//
// // ============================================================
// // 4. BLoC
// // ============================================================
// class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
//   final AppwriteService _appwrite = AppwriteService();
//
//   AppointmentBloc() : super(AppointmentState.initial()) {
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
//   }
//
//   void _onStarted(
//       AppointmentStarted event,
//       Emitter<AppointmentState> emit,
//       ) {
//     add(LoadAvailableSlots(
//       profileId: event.profileId,
//       date: DateTime.now(),
//     ));
//     add(LoadMonthlyAppointments(
//       profileId: event.profileId,
//       month: DateTime.now(),
//     ));
//   }
//
//   Future<void> _onLoadAvailableSlots(
//       LoadAvailableSlots event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.section('LOAD AVAILABLE SLOTS');
//     AppwriteLogger.info('Date: ${_formatDate(event.date)}');
//
//     emit(state.copyWith(
//       isLoading: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     try {
//       final result = await _appwrite.getAvailableSlots(
//         event.profileId,
//         _formatDate(event.date),
//       );
//
//       if (result.containsKey('error')) {
//         emit(state.copyWith(
//           isLoading: false,
//           errorMessage: result['error'] as String,
//           availableSlots: [],
//           selectedTime: null,
//         ));
//         return;
//       }
//
//       final availableSlots = List<String>.from(result['availableSlots'] ?? []);
//       final bookedSlots = List<String>.from(result['bookedSlots'] ?? []);
//       final allSlots = List<String>.from(result['allSlots'] ?? []);
//
//       String? selectedTime = state.selectedTime;
//       if (selectedTime != null && !availableSlots.contains(selectedTime)) {
//         selectedTime = null;
//       }
//
//       emit(state.copyWith(
//         isLoading: false,
//         availableSlots: availableSlots,
//         bookedSlots: bookedSlots,
//         allSlots: allSlots,
//         selectedTime: selectedTime,
//         selectedDate: event.date,
//         errorMessage: null,
//       ));
//
//       AppwriteLogger.success('Available slots loaded: ${availableSlots.length}');
//     } catch (e) {
//       AppwriteLogger.error('Error loading available slots', e);
//       emit(state.copyWith(
//         isLoading: false,
//         errorMessage: 'خطا در بارگذاری: $e',
//         availableSlots: [],
//         selectedTime: null,
//       ));
//     }
//   }
//
//   Future<void> _onLoadMonthlyAppointments(
//       LoadMonthlyAppointments event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.section('LOAD MONTHLY APPOINTMENTS');
//     AppwriteLogger.info('Month: ${event.month.year}-${event.month.month}');
//
//     try {
//       final jalaliMonth = Jalali.fromDateTime(event.month);
//       final persianYear = jalaliMonth.year;
//       final persianMonth = jalaliMonth.month;
//
//       AppwriteLogger.info('Persian Month: $persianYear-$persianMonth');
//
//       final result = await _appwrite.getMonthlyAppointments(
//         event.profileId,
//         persianYear,
//         persianMonth,
//       );
//
//       if (result.containsKey('error')) {
//         AppwriteLogger.warning('Error loading monthly appointments: ${result['error']}');
//         return;
//       }
//
//       final grouped = result['groupedByDate'] as Map<String, List<Document>>;
//
//       emit(state.copyWith(
//         monthlyAppointments: grouped,
//         daysWithAppointments: grouped.keys.toSet(),
//       ));
//
//       AppwriteLogger.success('Monthly appointments loaded: ${result['total']} total');
//       AppwriteLogger.data('Days with appointments: ${grouped.keys.join(', ')}');
//     } catch (e) {
//       AppwriteLogger.error('Error loading monthly appointments', e);
//     }
//   }
//
//   Future<void> _onSelectDate(
//       SelectDate event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.ui('Date selected: ${_formatDate(event.date)}');
//
//     if (_formatDate(event.date) == _formatDate(state.selectedDate)) {
//       AppwriteLogger.debug('Same date selected, skipping reload');
//       return;
//     }
//
//     emit(state.copyWith(
//       selectedDate: event.date,
//       selectedTime: null,
//     ));
//   }
//
//   void _onSelectTime(
//       SelectTime event,
//       Emitter<AppointmentState> emit,
//       ) {
//     AppwriteLogger.ui('Time selected: ${event.time}');
//     emit(state.copyWith(selectedTime: event.time));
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
//     AppwriteLogger.ui('Month changed to: ${newMonth.month}/${newMonth.year}');
//     emit(state.copyWith(currentMonth: newMonth));
//
//     // بارگذاری رزروهای ماه جدید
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
//     if (state.selectedTime == null) {
//       AppwriteLogger.warning('Cannot open form: No time selected');
//       return;
//     }
//     AppwriteLogger.ui('Opening form for time: ${state.selectedTime}');
//     emit(state.copyWith(showForm: true));
//   }
//
//   void _onCloseForm(
//       CloseForm event,
//       Emitter<AppointmentState> emit,
//       ) {
//     AppwriteLogger.ui('Closing form');
//     emit(state.copyWith(showForm: false));
//   }
//
//   Future<void> _onSubmitReservation(
//       SubmitReservation event,
//       Emitter<AppointmentState> emit,
//       ) async {
//     AppwriteLogger.section('SUBMIT RESERVATION');
//     AppwriteLogger.info('User: ${event.fullname}');
//     AppwriteLogger.info('Time: ${event.time}');
//
//     emit(state.copyWith(
//       isSubmitting: true,
//       errorMessage: null,
//       successMessage: null,
//     ));
//
//     try {
//       final result = await _appwrite.createAppointment(
//         profileId: event.profileId,
//         fullname: event.fullname,
//         phone: event.phone,
//         date: event.date,
//         time: event.time,
//       );
//
//       if (result.containsKey('error')) {
//         AppwriteLogger.warning('Reservation failed: ${result['error']}');
//         emit(state.copyWith(
//           isSubmitting: false,
//           errorMessage: result['error'] as String,
//         ));
//         return;
//       }
//
//       AppwriteLogger.success('✅ Appointment created successfully!');
//
//       final appointmentData = result['appointment'] as Map<String, dynamic>;
//       final appointmentTime = appointmentData['appointment_time'] as String;
//       final appointmentDate = appointmentData['appointment_date_only'] as String;
//       final appointmentId = appointmentData['\$id'] as String;
//
//       final updatedBookedSlots = List<String>.from(state.bookedSlots)..add(appointmentTime);
//       final updatedAvailableSlots = state.allSlots
//           .where((slot) => !updatedBookedSlots.contains(slot))
//           .toList();
//
//       final updatedMonthlyAppointments = Map<String, List<Document>>.from(state.monthlyAppointments);
//
//       final newDoc = Document.fromMap({
//         '\$id': appointmentId,
//         '\$collectionId': 'appointments',
//         '\$databaseId': AppwriteService.databaseId,
//         '\$createdAt': DateTime.now().toIso8601String(),
//         '\$updatedAt': DateTime.now().toIso8601String(),
//         '\$permissions': [],
//         '\$sequence': 0,
//         'appointment_time': appointmentTime,
//         'appointment_date_only': appointmentDate,
//         'user_fullname': event.fullname,
//         'user_phone': event.phone,
//         'status': ['registered'],
//         'profile_id': event.profileId,
//       });
//
//       if (updatedMonthlyAppointments.containsKey(appointmentDate)) {
//         updatedMonthlyAppointments[appointmentDate]!.add(newDoc);
//       } else {
//         updatedMonthlyAppointments[appointmentDate] = [newDoc];
//       }
//
//       final updatedDaysWithAppointments = Set<String>.from(state.daysWithAppointments)
//         ..add(appointmentDate);
//
//       emit(state.copyWith(
//         isSubmitting: false,
//         availableSlots: updatedAvailableSlots,
//         bookedSlots: updatedBookedSlots,
//         monthlyAppointments: updatedMonthlyAppointments,
//         daysWithAppointments: updatedDaysWithAppointments,
//         selectedTime: null,
//         showForm: false,
//         successMessage: '✅ رزرو شما با موفقیت ثبت شد',
//       ));
//
//     } catch (e) {
//       AppwriteLogger.error('Reservation error', e);
//       emit(state.copyWith(
//         isSubmitting: false,
//         errorMessage: 'خطا در ثبت رزرو: $e',
//       ));
//     }
//   }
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
//
//   String _formatDate(DateTime date) {
//     final persianDate = Jalali.fromDateTime(date);
//     return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
//   }
// }
//
// // ============================================================
// // 5. Main App
// // ============================================================
// void main() {
//   AppwriteLogger.section('🚀 APP STARTING');
//   AppwriteLogger.info('Initializing Appwrite Service...');
//   AppwriteService().init();
//   AppwriteLogger.success('Appwrite Service initialized successfully');
//
//   AppwriteLogger.info('Starting Flutter App with BLoC...');
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'سیستم رزرو',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         fontFamily: 'Vazir',
//         primarySwatch: Colors.orange,
//         useMaterial3: true,
//         scaffoldBackgroundColor: Colors.grey.shade50,
//       ),
//       home: BlocProvider(
//         create: (context) => AppointmentBloc(),
//         child: const MainScreen(profileId: '6a33caa40004140ee884'),
//       ),
//     );
//   }
// }
//
// // ============================================================
// // 6. Main Screen
// // ============================================================
// class MainScreen extends StatelessWidget {
//   final String profileId;
//
//   const MainScreen({Key? key, required this.profileId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('سیستم رزرو'),
//         centerTitle: true,
//         elevation: 0,
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Column(
//                 children: [
//                   Icon(Icons.calendar_today, size: 60, color: Colors.orange),
//                   SizedBox(height: 16),
//                   Text(
//                     'برای رزرو زمان کلیک کنید',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                   ),
//                   Text(
//                     'زمان مورد نظر خود را انتخاب کنید',
//                     style: TextStyle(fontSize: 13, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 40),
//             ElevatedButton.icon(
//               onPressed: () => _showAppointmentBottomSheet(context, profileId),
//               icon: const Icon(Icons.add),
//               label: const Text(
//                 'رزرو جدید',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.orange,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 elevation: 5,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showAppointmentBottomSheet(BuildContext context, String profileId) {
//     final bloc = context.read<AppointmentBloc>();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//       ),
//       builder: (context) {
//         return BlocProvider<AppointmentBloc>.value(
//           value: bloc,
//           child: AppointmentBottomSheet(profileId: profileId),
//         );
//       },
//     );
//   }
// }
//
// // ============================================================
// // 7. Appointment Bottom Sheet با JalaliTableCalendar
// // ============================================================
// class AppointmentBottomSheet extends StatefulWidget {
//   final String profileId;
//   const AppointmentBottomSheet({Key? key, required this.profileId})
//       : super(key: key);
//
//   @override
//   State<AppointmentBottomSheet> createState() => _AppointmentBottomSheetState();
// }
//
// class _AppointmentBottomSheetState extends State<AppointmentBottomSheet> {
//   bool _isInitialized = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_isInitialized) {
//         _isInitialized = true;
//         context.read<AppointmentBloc>().add(
//           AppointmentStarted(profileId: widget.profileId),
//         );
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<AppointmentBloc, AppointmentState>(
//       listener: (context, state) {
//         if (state.errorMessage != null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.errorMessage!),
//               backgroundColor: Colors.red,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetError());
//         }
//
//         if (state.successMessage != null) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.successMessage!),
//               backgroundColor: Colors.green,
//               behavior: SnackBarBehavior.floating,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               duration: const Duration(seconds: 2),
//             ),
//           );
//           context.read<AppointmentBloc>().add(ResetSuccess());
//         }
//       },
//       builder: (context, state) {
//         return DraggableScrollableSheet(
//           initialChildSize: 0.95,
//           minChildSize: 0.5,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return _AppointmentBottomSheetContent(
//               profileId: widget.profileId,
//               scrollController: scrollController,
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// class _AppointmentBottomSheetContent extends StatefulWidget {
//   final String profileId;
//   final ScrollController scrollController;
//
//   const _AppointmentBottomSheetContent({
//     required this.profileId,
//     required this.scrollController,
//   });
//
//   @override
//   State<_AppointmentBottomSheetContent> createState() =>
//       _AppointmentBottomSheetContentState();
// }
//
// class _AppointmentBottomSheetContentState
//     extends State<_AppointmentBottomSheetContent> {
//   final fullnameController = TextEditingController();
//   final phoneController = TextEditingController();
//
//   // اضافه کردن کنترلر برای PageView
//   late PageController _pageController;
//   int _currentPage = 0;
//   Jalali? _currentDisplayMonth;
//
//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//
//     // محاسبه صفحه اولیه بر اساس ماه جاری
//     final now = Jalali.now();
//     final initialPage = (now.year - 1304) * 12 + (now.month - 1);
//     _currentPage = initialPage;
//     _currentDisplayMonth = now;
//
//     // تنظیم PageController به صفحه اولیه
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _pageController.jumpToPage(initialPage);
//     });
//   }
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//     fullnameController.dispose();
//     phoneController.dispose();
//     super.dispose();
//   }
//
//   // متد برای تبدیل ایندکس به تاریخ شمسی
//   Jalali _getDateFromPage(int page) {
//     int year = 1304 + (page ~/ 12);
//     int month = (page % 12) + 1;
//     return Jalali(year, month, 1);
//   }
//
//   // بررسی اینکه آیا ماه جاری است یا نه
//   bool _isCurrentMonth(Jalali date) {
//     final now = Jalali.now();
//     return date.year == now.year && date.month == now.month;
//   }
//
//   String _formatDate(DateTime date) {
//     final persianDate = Jalali.fromDateTime(date);
//     return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<AppointmentBloc, AppointmentState>(
//       builder: (context, state) {
//         return SingleChildScrollView(
//           controller: widget.scrollController,
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Center(
//                 child: Container(
//                   width: 50,
//                   height: 5,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'انتخاب تاریخ و زمان',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 'تاریخ مورد نظر را انتخاب کنید',
//                 style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//               ),
//               const SizedBox(height: 20),
//
//               // =============== تقویم با JalaliTableCalendar و کنترل دستی ===============
//               _buildCalendarWithCustomControls(context, state),
//               const SizedBox(height: 20),
//
//               // =============== اطلاعات روز انتخاب شده ===============
//               _buildSelectedDayInfo(context, state),
//               const SizedBox(height: 20),
//
//               // =============== زمان‌های خالی ===============
//               if (state.selectedDate != null) ...[
//                 _buildTimeSlots(context, state),
//                 const SizedBox(height: 20),
//               ],
//
//               // =============== دکمه ثبت ===============
//               _buildBottomButton(context, state),
//
//               // =============== فرم ===============
//               if (state.showForm) ...[
//                 const SizedBox(height: 20),
//                 const Divider(thickness: 2),
//                 const SizedBox(height: 20),
//                 _buildReservationForm(context, widget.profileId, state),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   // =============== تقویم با کنترل دستی ===============
//   Widget _buildCalendarWithCustomControls(BuildContext context, AppointmentState state) {
//     // ساخت events برای تقویم
//     Map<DateTime, List<dynamic>> events = {};
//     Map<DateTime, int> appointmentCounts = {};
//     List<HolyDay> fullDays = [];
//     List<HolyDay> busyDays = [];
//
//     final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
//
//     state.monthlyAppointments.forEach((dateString, documents) {
//       final parts = dateString.split('-');
//       if (parts.length == 3) {
//         final year = int.parse(parts[0]);
//         final month = int.parse(parts[1]);
//         final day = int.parse(parts[2]);
//         final jalaliDate = Jalali(year, month, day);
//         final gregorianDate = jalaliDate.toDateTime();
//
//         events[gregorianDate] = documents.map((doc) => doc.data).toList();
//
//         final count = documents.length;
//         appointmentCounts[gregorianDate] = count;
//
//         if (count >= totalCapacity) {
//           fullDays.add(HolyDay(year: year, month: month, day: day));
//         } else if (count >= totalCapacity / 2) {
//           busyDays.add(HolyDay(year: year, month: month, day: day));
//         }
//       }
//     });
//
//     // هدر سفارشی با دکمه‌های کنترل
//     return Column(
//       children: [
//         // هدر سفارشی
//         _buildCustomHeader(context, state),
//         const SizedBox(height: 8),
//         // روزهای هفته
//         _buildCustomDaysOfWeek(),
//         // تقویم
//         SizedBox(
//           height: 350,
//           child: PageView.builder(
//             controller: _pageController,
//             onPageChanged: (int page) {
//               setState(() {
//                 _currentPage = page;
//                 _currentDisplayMonth = _getDateFromPage(page);
//               });
//
//               // بارگذاری رزروهای ماه جدید
//               final jalaliDate = _getDateFromPage(page);
//               final gregorianDate = jalaliDate.toDateTime();
//               final bloc = context.read<AppointmentBloc>();
//               bloc.add(LoadMonthlyAppointments(
//                 profileId: widget.profileId,
//                 month: gregorianDate,
//               ));
//             },
//             itemCount: 2400,
//             itemBuilder: (context, index) {
//               int year = 1304 + (index ~/ 12);
//               int month = (index % 12) + 1;
//               Jalali firstDayOfMonth = Jalali(year, month, 1);
//               int daysInMonth = firstDayOfMonth.monthLength;
//               int startingWeekday = firstDayOfMonth.weekDay;
//
//               return _buildGridView(
//                 context,
//                 state,
//                 year,
//                 month,
//                 daysInMonth,
//                 startingWeekday,
//                 events,
//                 fullDays,
//                 busyDays,
//                 totalCapacity,
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   // =============== هدر سفارشی ===============
//   Widget _buildCustomHeader(BuildContext context, AppointmentState state) {
//     final now = Jalali.now();
//     final currentDisplay = _currentDisplayMonth ?? now;
//
//     final List<String> monthNames = [
//       'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
//       'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
//     ];
//
//     // بررسی اینکه آیا ماه جاری است
//     final bool isCurrentMonth = _isCurrentMonth(currentDisplay);
//
//     return Container(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           // دکمه قبلی - فقط اگر ماه جاری نباشه فعاله
//           Opacity(
//             opacity: isCurrentMonth ? 0.3 : 1.0,
//             child: IconButton(
//               icon: const Icon(Icons.chevron_left, color: Colors.orange),
//               onPressed: isCurrentMonth
//                   ? null
//                   : () {
//                 if (_currentPage > 0) {
//                   _pageController.previousPage(
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.ease,
//                   );
//                 }
//               },
//             ),
//           ),
//           Text(
//             '${monthNames[currentDisplay.month - 1]} ${currentDisplay.year}',
//             style: const TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.orange,
//             ),
//           ),
//           // دکمه بعدی - همیشه فعال
//           IconButton(
//             icon: const Icon(Icons.chevron_right, color: Colors.orange),
//             onPressed: () {
//               _pageController.nextPage(
//                 duration: const Duration(milliseconds: 300),
//                 curve: Curves.ease,
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   // =============== روزهای هفته ===============
//   Widget _buildCustomDaysOfWeek() {
//     const daysOfWeek = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: List.generate(7, (index) {
//         final fridayColor = daysOfWeek[index] == 'جمعه' ? Colors.red : null;
//         return Container(
//           padding: const EdgeInsets.symmetric(vertical: 5.0),
//           child: Center(
//             child: Text(
//               daysOfWeek[index],
//               style: TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.bold,
//                 color: fridayColor ?? Colors.grey,
//               ),
//             ),
//           ),
//         );
//       }),
//     );
//   }
//
//   // =============== گرید روزها ===============
//   Widget _buildGridView(
//       BuildContext context,
//       AppointmentState state,
//       int year,
//       int month,
//       int daysInMonth,
//       int startingWeekday,
//       Map<DateTime, List<dynamic>> events,
//       List<HolyDay> fullDays,
//       List<HolyDay> busyDays,
//       int totalCapacity,
//       ) {
//     return GridView.builder(
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 7,
//         mainAxisSpacing: 5,
//         mainAxisExtent: 50,
//       ),
//       itemCount: daysInMonth + (startingWeekday - 1),
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemBuilder: (context, index) {
//         if (index < startingWeekday - 1) {
//           return Container();
//         } else {
//           int day = index - (startingWeekday - 2);
//           if (day > daysInMonth) {
//             day = daysInMonth;
//           }
//           Jalali date = Jalali(year, month, day);
//           DateTime gregorianDate = date.toDateTime();
//
//           // بررسی انتخاب
//           bool isSelected = _isSameDate(gregorianDate, state.selectedDate);
//           bool isToday = _isToday(gregorianDate);
//
//           // بررسی رزروها
//           final eventsForDay = events[gregorianDate] ?? [];
//           final count = eventsForDay.length;
//           final hasAppointment = count > 0;
//
//           // تعیین رنگ پس‌زمینه
//           Color? bgColor;
//           Color textColor = Colors.black87;
//
//           if (isSelected) {
//             bgColor = Colors.orange;
//             textColor = Colors.white;
//           } else if (isToday) {
//             bgColor = Colors.orange.shade50;
//             textColor = Colors.orange;
//           } else if (date.weekDay == 7) {
//             textColor = Colors.red;
//           } else if (count >= totalCapacity) {
//             bgColor = Colors.red.shade50;
//             textColor = Colors.red.shade700;
//           } else if (count >= totalCapacity * 0.7) {
//             bgColor = Colors.deepOrange.shade50;
//             textColor = Colors.deepOrange.shade700;
//           } else if (count >= totalCapacity * 0.4) {
//             bgColor = Colors.orange.shade50;
//             textColor = Colors.orange.shade700;
//           } else if (count > 0) {
//             bgColor = Colors.green.shade50;
//             textColor = Colors.green.shade700;
//           }
//
//           return GestureDetector(
//             onTap: () {
//               final bloc = context.read<AppointmentBloc>();
//               bloc.add(SelectDate(gregorianDate));
//               bloc.add(LoadAvailableSlots(
//                 profileId: widget.profileId,
//                 date: gregorianDate,
//               ));
//             },
//             child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: bgColor,
//                     border: isSelected
//                         ? Border.all(color: Colors.orange, width: 3)
//                         : null,
//                   ),
//                   child: Center(
//                     child: Text(
//                       '${date.day}',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
//                         color: textColor,
//                       ),
//                     ),
//                   ),
//                 ),
//                 // نشانگر تعداد رزرو
//                 if (hasAppointment)
//                   Positioned(
//                     top: -9,
//                     right: -5,
//                     child: Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: count >= totalCapacity
//                             ? Colors.red
//                             : count >= totalCapacity * 0.7
//                             ? Colors.deepOrange
//                             : count >= totalCapacity * 0.4
//                             ? Colors.orange
//                             : Colors.green,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             spreadRadius: 2,
//                             blurRadius: 4,
//                           ),
//                         ],
//                       ),
//                       constraints: const BoxConstraints(
//                         minWidth: 22,
//                         minHeight: 22,
//                       ),
//                       child: Center(
//                         child: Text(
//                           count.toString(),
//                           style: const TextStyle(
//                             fontSize: 11,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         }
//       },
//     );
//   }
//
//   bool _isSameDate(DateTime date1, DateTime date2) {
//     return date1.year == date2.year &&
//         date1.month == date2.month &&
//         date1.day == date2.day;
//   }
//
//   bool _isToday(DateTime date) {
//     final now = DateTime.now();
//     return _isSameDate(date, now);
//   }
//
//   // =============== اطلاعات روز انتخاب شده ===============
//   Widget _buildSelectedDayInfo(BuildContext context, AppointmentState state) {
//     final dateString = _formatDate(state.selectedDate);
//     final appointmentCount = state.monthlyAppointments[dateString]?.length ?? 0;
//     final totalCapacity = state.allSlots.length > 0 ? state.allSlots.length : 14;
//
//     if (appointmentCount == 0) {
//       return Container();
//     }
//
//     String status;
//     Color statusColor;
//     IconData statusIcon;
//
//     if (appointmentCount >= totalCapacity) {
//       status = 'کاملاً پر';
//       statusColor = Colors.red;
//       statusIcon = Icons.block;
//     } else if (appointmentCount >= totalCapacity * 0.7) {
//       status = 'تقریباً پر';
//       statusColor = Colors.deepOrange;
//       statusIcon = Icons.warning;
//     } else if (appointmentCount >= totalCapacity * 0.4) {
//       status = 'نیمه‌پر';
//       statusColor = Colors.orange;
//       statusIcon = Icons.hourglass_top;
//     } else {
//       status = 'دارای ظرفیت';
//       statusColor = Colors.green;
//       statusIcon = Icons.check_circle;
//     }
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: statusColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: statusColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Icon(statusIcon, color: statusColor, size: 20),
//               const SizedBox(width: 8),
//               Text(
//                 'وضعیت روز: $status',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: statusColor,
//                 ),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             decoration: BoxDecoration(
//               color: statusColor,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               '$appointmentCount از $totalCapacity',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//
//   // =============== Time Slots ===============
//   Widget _buildTimeSlots(BuildContext context, AppointmentState state) {
//     if (state.isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(20),
//           child: CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
//           ),
//         ),
//       );
//     }
//
//     if (state.availableSlots.isEmpty) {
//       final dateString = _formatDate(state.selectedDate);
//       final appointmentCount = state.monthlyAppointments[dateString]?.length ?? 0;
//       final totalSlots = state.allSlots.length;
//
//       String message;
//       Color iconColor;
//       IconData iconData;
//
//       if (appointmentCount >= totalSlots && totalSlots > 0) {
//         message = '⛔ روز مورد نظر کاملاً پر شده است';
//         iconColor = Colors.red;
//         iconData = Icons.block;
//       } else if (state.errorMessage != null) {
//         message = state.errorMessage!;
//         iconColor = Colors.orange;
//         iconData = Icons.warning;
//       } else {
//         message = 'هیچ زمانی برای این روز موجود نیست';
//         iconColor = Colors.grey.shade400;
//         iconData = Icons.access_time;
//       }
//
//       return Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: message.contains('پر شده')
//               ? Colors.red.shade50
//               : Colors.grey.shade50,
//           borderRadius: BorderRadius.circular(12),
//           border: message.contains('پر شده')
//               ? Border.all(color: Colors.red.shade200)
//               : null,
//         ),
//         child: Column(
//           children: [
//             Icon(iconData, size: 40, color: iconColor),
//             const SizedBox(height: 10),
//             Text(
//               message,
//               style: TextStyle(
//                 color: iconColor,
//                 fontWeight: message.contains('پر شده')
//                     ? FontWeight.bold
//                     : FontWeight.normal,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             if (appointmentCount > 0)
//               Padding(
//                 padding: const EdgeInsets.only(top: 8),
//                 child: Text(
//                   'تعداد رزروها: $appointmentCount از $totalSlots',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'زمان‌های خالی',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//               decoration: BoxDecoration(
//                 color: Colors.green.shade50,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.green.shade200),
//               ),
//               child: Text(
//                 '${state.availableSlots.length} زمان موجود',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.green.shade700,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: state.availableSlots.map((time) {
//             final isSelected = state.selectedTime == time;
//             return GestureDetector(
//               onTap: () {
//                 context.read<AppointmentBloc>().add(SelectTime(time));
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                 decoration: BoxDecoration(
//                   gradient: isSelected
//                       ? const LinearGradient(
//                     colors: [Colors.orange, Colors.orangeAccent],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   )
//                       : null,
//                   color: isSelected ? null : Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: isSelected ? Colors.orange : Colors.grey.shade300,
//                     width: 2,
//                   ),
//                   boxShadow: isSelected
//                       ? [
//                     BoxShadow(
//                       color: Colors.orange.withOpacity(0.3),
//                       spreadRadius: 2,
//                       blurRadius: 8,
//                     ),
//                   ]
//                       : null,
//                 ),
//                 child: Text(
//                   time,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                     color: isSelected ? Colors.white : Colors.black87,
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
//
//   // =============== Bottom Button ===============
//   Widget _buildBottomButton(BuildContext context, AppointmentState state) {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: state.isSubmitting
//             ? null
//             : state.selectedTime == null
//             ? null
//             : () {
//           context.read<AppointmentBloc>().add(OpenForm());
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: state.selectedTime == null ? Colors.grey : Colors.orange,
//           foregroundColor: Colors.white,
//           padding: const EdgeInsets.symmetric(vertical: 16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           elevation: 0,
//         ),
//         child: state.isSubmitting
//             ? const SizedBox(
//           height: 20,
//           width: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//           ),
//         )
//             : Text(
//           state.selectedTime == null
//               ? 'ابتدا زمان را انتخاب کنید'
//               : 'ثبت رزرو',
//           style: const TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // =============== Reservation Form ===============
//   Widget _buildReservationForm(
//       BuildContext context,
//       String profileId,
//       AppointmentState state,
//       ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(Icons.person_outline, color: Colors.orange.shade400),
//             const SizedBox(width: 8),
//             const Text(
//               'اطلاعات شما',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             color: Colors.orange.shade50,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: Colors.orange.shade200),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.access_time, color: Colors.orange, size: 20),
//               const SizedBox(width: 8),
//               Text(
//                 'زمان انتخابی: ${_formatDate(state.selectedDate)} ${state.selectedTime ?? ''}',
//                 style: const TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//         TextField(
//           controller: fullnameController,
//           decoration: InputDecoration(
//             labelText: 'نام و نام خانوادگی',
//             hintText: 'مثال: علی رضایی',
//             prefixIcon: const Icon(Icons.person_outline),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.orange, width: 2),
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         TextField(
//           controller: phoneController,
//           keyboardType: TextInputType.phone,
//           decoration: InputDecoration(
//             labelText: 'شماره تماس',
//             hintText: 'مثال: 09123456789',
//             prefixIcon: const Icon(Icons.phone_outlined),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.orange, width: 2),
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: state.isSubmitting
//                     ? null
//                     : () {
//                   context.read<AppointmentBloc>().add(CloseForm());
//                 },
//                 style: OutlinedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   side: BorderSide(color: Colors.grey.shade400),
//                 ),
//                 child: const Text('بازگشت'),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: ElevatedButton(
//                 onPressed: state.isSubmitting
//                     ? null
//                     : () {
//                   if (fullnameController.text.trim().isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('لطفاً نام و نام خانوادگی را وارد کنید'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//                   if (phoneController.text.trim().isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text('لطفاً شماره تماس را وارد کنید'),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//                   context.read<AppointmentBloc>().add(
//                     SubmitReservation(
//                       profileId: profileId,
//                       fullname: fullnameController.text.trim(),
//                       phone: phoneController.text.trim(),
//                       date: _formatDate(state.selectedDate),
//                       time: state.selectedTime!,
//                     ),
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: state.isSubmitting
//                     ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 )
//                     : const Text(
//                   'ثبت رزرو',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
