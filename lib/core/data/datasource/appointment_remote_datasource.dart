// lib/core/data/datasource/appointment_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/data/models/appointment_models.dart';
import 'package:link_mita/core/data/models/working_hour_model.dart';
import 'package:link_mita/core/data/datasource/services/api_client.dart';
import 'package:link_mita/core/data/datasource/services/api_constant.dart';

abstract class AppointmentRemoteDataSource {
  Future<List<WorkingHour>> getWorkingHours(String profileId);
  Future<List<Appointment>> getAppointmentsByDate(
      String profileId,
      String date,
      );
  Future<Appointment> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  });
  Future<List<Appointment>> searchAppointments({
    required String profileId,
    required String phone,
    int limit = 50,  // ✅ اضافه کردن limit
    String? cursor,   // ✅ اضافه کردن cursor
  });
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final ApiClient _apiClient;

  const AppointmentRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<WorkingHour>> getWorkingHours(String profileId) async {
    try {
      final response = await _apiClient.getFikaro(
        endpoint: ApiConstant.workingHours,
        queryParameters: {
          'filter[profiles_id]': profileId,
          'is_active': '1',
        },
        converter: (data) => data,
      );

      final List<dynamic> workingHoursData = response['data'] ?? [];
      return workingHoursData
          .map((e) => WorkingHour.fromModel(
        WorkingHourModel.fromJson(e as Map<String, dynamic>),
      ))
          .toList();
    } catch (e) {
      print('❌ خطا در دریافت ساعات کاری: $e');
      return [];
    }
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    try {
      final response = await _apiClient.getFikaro(
        endpoint: ApiConstant.appointments,
        queryParameters: {
          'filter[profiles_id]': profileId,
          'filter[appointment_date_only]': date,
          'sort': '-appointment_time_start', // ✅ مرتب‌سازی بر اساس زمان
        },
        converter: (data) => data,
      );

      final List<dynamic> appointmentsData = response['data'] ?? [];
      return appointmentsData
          .map((e) => Appointment.fromModel(
        AppointmentModel.fromJson(e as Map<String, dynamic>),
      ))
          .where((app) => app.isRegistered)
          .toList();
    } catch (e) {
      print('❌ خطا در دریافت رزروها: $e');
      return [];
    }
  }

// در appointment_remote_datasource.dart
// در appointment_remote_datasource.dart

  @override
  Future<Appointment> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  }) async {
    try {
      final response = await _apiClient.postFikaro(
        endpoint: '/fn/validate_appointment',
        data: {
          'profiles_id': profileId,
          'user_fullname': userFullname,
          'user_phone': userPhone,
          'appointment_date_only': appointmentDate,
          'appointment_time_start': appointmentTimeStart,
          'appointment_time_end': appointmentTimeEnd,
          'service_duration': serviceDuration,
          'status': 'registered',
        },
        converter: (data) => data,
      );

      // ✅ پاسخ از اندپوینت HTTP به این شکله:
      // {
      //   "success": true,
      //   "message": "رزرو با موفقیت ثبت شد",
      //   "data": { ... Appointment ... }
      // }

      final appointmentData = response['data'] as Map<String, dynamic>;
      final model = AppointmentModel.fromJson(appointmentData);
      return Appointment.fromModel(model);
    } catch (e) {
      print('❌ خطا در ایجاد رزرو: $e');
      rethrow;
    }
  }
  @override
  Future<List<Appointment>> searchAppointments({
    required String profileId,
    required String phone,
    int limit = 50,
    String? cursor,
  }) async {
    try {
      print('🔍 جستجوی رزروها با شماره: $phone');
      print('   cursor: $cursor');

      final queryParams = {
        'filter[profiles_id]': profileId,
        'filter[user_phone]': phone,
        'limit': limit.toString(),
        'sort': '-createdAt', // ✅ جدیدترین اول
      };

      // ✅ اضافه کردن cursor اگر موجود باشد
      if (cursor != null && cursor.isNotEmpty) {
        queryParams['cursor'] = cursor;
      }

      final response = await _apiClient.getFikaro(
        endpoint: ApiConstant.appointments,
        queryParameters: queryParams,
        converter: (data) => data,
      );

      final List<dynamic> appointmentsData = response['data'] ?? [];
      final pagination = response['pagination'] as Map<String, dynamic>?;
      final nextCursor = pagination?['nextCursor'] as String?;

      print('📦 تعداد رکوردها در این صفحه: ${appointmentsData.length}');
      print('📌 nextCursor: $nextCursor');

      final appointments = appointmentsData
          .map((e) => Appointment.fromModel(
        AppointmentModel.fromJson(e as Map<String, dynamic>),
      ))
          .where((app) => app.isRegistered)
          .toList();

      // ✅ اگر صفحه بعدی وجود داشت، به صورت بازگشتی ادامه بده
      if (nextCursor != null && nextCursor.isNotEmpty) {
        print('🔄 دریافت صفحه بعدی...');
        final nextPage = await searchAppointments(
          profileId: profileId,
          phone: phone,
          limit: limit,
          cursor: nextCursor,
        );
        appointments.addAll(nextPage);
      }

      print('✅ تعداد کل رزروها: ${appointments.length}');
      return appointments;
    } catch (e) {
      print('❌ خطا در جستجوی رزروها: $e');
      return [];
    }
  }


}