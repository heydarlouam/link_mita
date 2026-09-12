// lib/core/data/datasource/services/supabase_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/appointment_models.dart';
import 'package:link_mita/core/data/models/working_hour_model.dart';
import 'package:shamsi_date/shamsi_date.dart';

@lazySingleton
class SupabaseService {
  final SupabaseClient _client;

  SupabaseService() : _client = Supabase.instance.client;

  // ============================================================
  // APPOINTMENTS
  // ============================================================
  Future<List<AppointmentModel>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    print('🟠 getAppointmentsByDate: profileId=$profileId, date=$date');
    try {
      final response = await _client.rpc(
        'get_appointments_by_date',
        params: {
          'p_profiles_id': profileId,
          'p_date': date,
        },
      );

      print('✅ Appointments from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => AppointmentModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      print('❌ getAppointmentsByDate error: $e');
      return [];
    }
  }
  // Future<List<AppointmentModel>> getAppointmentsByDate(
  //     String profileId,
  //     String date,
  //     ) async {
  //   try {
  //     final response = await _client
  //         .from('appointments')
  //         .select()
  //         .eq('profiles_id', profileId)
  //         .eq('appointment_date_only', date)
  //         .inFilter('status', ['registered', 'confirmed']);
  //
  //     return response.map((e) => AppointmentModel.fromJson(e)).toList();
  //   } catch (e) {
  //     return [];
  //   }
  // }

  Future<AppointmentModel> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  }) async {
    final response = await _client.functions.invoke(
      'create-appointment',
      body: {
        'profiles_id': profileId,
        'user_fullname': userFullname,
        'user_phone': userPhone,
        'appointment_date_only': appointmentDate,
        'appointment_time_start': appointmentTimeStart,
        'appointment_time_end': appointmentTimeEnd,
      },
    );

    final data = response.data['data'];
    return AppointmentModel.fromJson(data);
  }

  Future<List<AppointmentModel>> searchAppointments({
    required String profileId,
    required String phone,
    int offset = 0,
    int limit = 10,
  }) async {
    print('🟠 searchAppointments: profileId=$profileId, phone=$phone, offset=$offset, limit=$limit');
    try {
      final response = await _client.rpc(
        'search_appointments',
        params: {
          'p_profiles_id': profileId,
          'p_phone': phone,
          'p_offset': offset,
          'p_limit': limit,
        },
      );

      print('✅ Search from RPC: ${(response as List?)?.length ?? 0} items');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => AppointmentModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      print('❌ searchAppointments error: $e');
      throw Exception('خطا در جستجوی رزروها: $e');
    }
  }

  // ============================================================
  // WORKING HOURS
  // ============================================================
  Future<List<WorkingHourModel>> getWorkingHours(String profileId) async {
    print('🟠 SupabaseService.getWorkingHours: $profileId');
    try {
      final response = await _client.rpc(
        'get_working_hours_by_profile',
        params: {'p_profiles_id': profileId},
      );

      print('✅ WorkingHours from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => WorkingHourModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      print('❌ getWorkingHours error: $e');
      throw Exception('خطا در دریافت ساعات کاری: $e');
    }
  }
  // Future<List<WorkingHourModel>> getWorkingHours(String profileId) async {
  //   try {
  //     final response = await _client
  //         .from('working_hours')
  //         .select()
  //         .eq('profiles_id', profileId)
  //         .eq('is_active', 1);
  //
  //     return response.map((e) => WorkingHourModel.fromJson(e)).toList();
  //   } catch (e) {
  //     throw Exception('خطا در دریافت ساعات کاری: $e');
  //   }
  // }

  // ============================================================
  // PROFILE
  // ============================================================

  Future<Map<String, dynamic>> getProfile({
    String? pathUrl,
    String? domainUrl,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'get-profile',
        body: {
          if (pathUrl != null) 'path_url': pathUrl,
          if (domainUrl != null) 'domain_url': domainUrl,
        },
      );

      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw Exception(data['message'] ?? 'پروفایل یافت نشد');
      }

      return data['profile'];
    } catch (e) {
      throw Exception('خطا در دریافت پروفایل: $e');
    }
  }

  // ============================================================
  // VISIT
  // ============================================================

  Future<void> increaseVisit(String linkId) async {
    try {
      await _client.functions.invoke(
        'visit-profile-link',
        body: {'id': linkId},
      );
    } catch (e) {
      // silent fail
    }
  }

  // ============================================================
  // CATEGORIES
  // ============================================================

  Future<List<Map<String, dynamic>>> getCategories(String profileId) async {
    print('🟠 SupabaseService.getCategories: $profileId');
    try {
      final response = await _client.rpc(
        'get_categories_by_profile',
        params: {'p_profiles_id': profileId},
      );

      print('✅ Categories from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      print('❌ getCategories error: $e');
      return [];
    }
  }
  Future<List<Map<String, dynamic>>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 10,
      }) async {
    print('🟠 SupabaseService.getCategoryItems: categoryId=$categoryId');
    try {
      final response = await _client.rpc(
        'get_category_items',
        params: {
          'p_profile_categories_id': categoryId,
          'p_offset': offset,
          'p_limit': limit,
        },
      );

      print('✅ Items from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      print('❌ getCategoryItems error: $e');
      return [];
    }
  }
  // Future<List<Map<String, dynamic>>> getCategoryItems(
  //     String categoryId, {
  //       int offset = 0,
  //       int limit = 10,
  //     }) async {
  //   try {
  //     final response = await _client
  //         .from('category_items')
  //         .select()
  //         .eq('profile_categories_id', categoryId)
  //         .eq('is_active', true)
  //         .range(offset, offset + limit - 1);
  //
  //     return List<Map<String, dynamic>>.from(response);
  //   } catch (e) {
  //     return [];
  //   }
  // }

  // ============================================================
  // MONTHLY APPOINTMENTS
  // ============================================================

  Future<Map<String, dynamic>> getMonthlyAppointments(
      String profileId,
      int year,
      int month,
      ) async {
    try {
      final jalaliMonth = Jalali(year, month, 1);
      final daysInMonth = jalaliMonth.monthLength;

      final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
      final endDate =
          '$year-${month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';

      final response = await _client
          .from('appointments')
          .select()
          .eq('profiles_id', profileId)
          .gte('appointment_date_only', startDate)
          .lte('appointment_date_only', endDate)
          .inFilter('status', ['registered', 'confirmed'])
          .order('appointment_date_only', ascending: true)
          .order('appointment_time_start', ascending: true);

      final allDocuments = List<Map<String, dynamic>>.from(response);

      final grouped = <String, List<Map<String, dynamic>>>{};
      for (var doc in allDocuments) {
        final date = doc['appointment_date_only'] as String? ?? '';
        if (date.isNotEmpty) {
          grouped.putIfAbsent(date, () => []);
          grouped[date]!.add(doc);
        }
      }

      return {
        'appointments': allDocuments,
        'groupedByDate': grouped,
        'total': allDocuments.length,
      };
    } catch (e) {
      return {'error': 'خطا در دریافت رزروهای ماه: $e'};
    }
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForDate(
      String profileId,
      String date,
      ) async {
    try {
      final response = await _client
          .from('appointments')
          .select()
          .eq('profiles_id', profileId)
          .eq('appointment_date_only', date)
          .inFilter('status', ['registered', 'confirmed'])
          .order('appointment_time_start', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('خطا در دریافت رزروها: $e');
    }
  }
}