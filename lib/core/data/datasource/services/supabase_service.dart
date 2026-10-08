// lib/core/data/datasource/services/supabase_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/appointment_models.dart';
import 'package:link_mita/core/data/models/working_hour_model.dart';
import 'package:flutter/foundation.dart';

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
    debugPrint('🟠 getAppointmentsByDate: profileId=$profileId, date=$date');
    try {
      final response = await _client.rpc(
        'get_appointments_by_date',
        params: {
          'p_profiles_id': profileId,
          'p_date': date,
        },
      );

      debugPrint('✅ Appointments from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => AppointmentModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      debugPrint('❌ getAppointmentsByDate error: $e');
      return [];
    }
  }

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
    debugPrint('🟠 searchAppointments: profileId=$profileId, phone=$phone, offset=$offset, limit=$limit');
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

      debugPrint('✅ Search from RPC: ${(response as List?)?.length ?? 0} items');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => AppointmentModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      debugPrint('❌ searchAppointments error: $e');
      throw Exception('خطا در جستجوی رزروها: $e');
    }
  }

  // ============================================================
  // WORKING HOURS
  // ============================================================
  Future<List<WorkingHourModel>> getWorkingHours(String profileId) async {
    debugPrint('🟠 SupabaseService.getWorkingHours: $profileId');
    try {
      final response = await _client.rpc(
        'get_working_hours_by_profile',
        params: {'p_profiles_id': profileId},
      );

      debugPrint('✅ WorkingHours from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => WorkingHourModel.fromJson(
          Map<String, dynamic>.from(e)
      )).toList();
    } catch (e) {
      debugPrint('❌ getWorkingHours error: $e');
      throw Exception('خطا در دریافت ساعات کاری: $e');
    }
  }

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
    debugPrint('🟠 SupabaseService.getCategories: $profileId');
    try {
      final response = await _client.rpc(
        'get_categories_by_profile',
        params: {'p_profiles_id': profileId},
      );

      debugPrint('✅ Categories from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      debugPrint('❌ getCategories error: $e');
      return [];
    }
  }
  Future<List<Map<String, dynamic>>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 10,
      }) async {
    debugPrint('🟠 SupabaseService.getCategoryItems: categoryId=$categoryId');
    try {
      final response = await _client.rpc(
        'get_category_items',
        params: {
          'p_profile_categories_id': categoryId,
          'p_offset': offset,
          'p_limit': limit,
        },
      );

      debugPrint('✅ Items from RPC: $response');

      if (response == null) return [];

      final list = response as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      debugPrint('❌ getCategoryItems error: $e');
      return [];
    }
  }
}

