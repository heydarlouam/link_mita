

import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
import '../models/appointment_domain.dart';


// lib/core/data/datasource/appointment_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/supabase_service.dart';
import '../models/appointment_domain.dart';
import '../models/appointment_models.dart';
import '../models/working_hour_model.dart';

abstract class AppointmentRemoteDataSource {
  Future<List<WorkingHour>> getWorkingHours(String profileId);
  Future<List<Appointment>> getAppointmentsByDate(String profileId, String date);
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
    int offset,
    int limit,
  });
  Future<Map<String, dynamic>> getProfile(String profileId);
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final SupabaseService _supabaseService;

  const AppointmentRemoteDataSourceImpl(this._supabaseService);

  @override
  Future<List<WorkingHour>> getWorkingHours(String profileId) async {
    final models = await _supabaseService.getWorkingHours(profileId);
    return models.map((model) => WorkingHour.fromModel(model)).toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    final models = await _supabaseService.getAppointmentsByDate(profileId, date);
    return models.map((model) => Appointment.fromModel(model)).toList();
  }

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
    final model = await _supabaseService.createAppointment(
      profileId: profileId,
      userFullname: userFullname,
      userPhone: userPhone,
      appointmentDate: appointmentDate,
      appointmentTimeStart: appointmentTimeStart,
      appointmentTimeEnd: appointmentTimeEnd,
      serviceDuration: serviceDuration,
    );
    return Appointment.fromModel(model);
  }

  @override
  Future<List<Appointment>> searchAppointments({
    required String profileId,
    required String phone,
    int offset = 0,
    int limit = 10,
  }) async {
    final models = await _supabaseService.searchAppointments(
      profileId: profileId,
      phone: phone,
      offset: offset,
      limit: limit,
    );
    return models.map((model) => Appointment.fromModel(model)).toList();
  }

  @override
  Future<Map<String, dynamic>> getProfile(String profileId) async {
    // در Supabase، پروفایل با path_url یا domain_url گرفته می‌شه
    return await _supabaseService.getProfile(pathUrl: profileId);
  }
}

// abstract class AppointmentRemoteDataSource {
//   Future<List<WorkingHour>> getWorkingHours(String profileId);
//   Future<List<Appointment>> getAppointmentsByDate(
//       String profileId,
//       String date,
//       );
//   Future<Appointment> createAppointment({
//     required String profileId,
//     required String userFullname,
//     required String userPhone,
//     required String appointmentDate,
//     required String appointmentTimeStart,
//     required String appointmentTimeEnd,
//     required int serviceDuration,
//   });
//   Future<List<Appointment>> searchAppointments({
//     required String profileId,
//     required String phone,
//   });
//   Future<Map<String, dynamic>> getProfile(String profileId);
// }
//
// @LazySingleton(as: AppointmentRemoteDataSource)
// class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const AppointmentRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<List<WorkingHour>> getWorkingHours(String profileId) async {
//     return await _appwriteService.getWorkingHours(profileId);
//   }
//
//   @override
//   Future<List<Appointment>> getAppointmentsByDate(
//       String profileId,
//       String date,
//       ) async {
//     return await _appwriteService.getAppointmentsByDate(profileId, date);
//   }
//
//   @override
//   Future<Appointment> createAppointment({
//     required String profileId,
//     required String userFullname,
//     required String userPhone,
//     required String appointmentDate,
//     required String appointmentTimeStart,
//     required String appointmentTimeEnd,
//     required int serviceDuration,
//   }) async {
//     return await _appwriteService.createAppointment(
//       profileId: profileId,
//       userFullname: userFullname,
//       userPhone: userPhone,
//       appointmentDate: appointmentDate,
//       appointmentTimeStart: appointmentTimeStart,
//       appointmentTimeEnd: appointmentTimeEnd,
//       serviceDuration: serviceDuration,
//     );
//   }
//
//   @override
//   Future<List<Appointment>> searchAppointments({
//     required String profileId,
//     required String phone,
//   }) async {
//     return await _appwriteService.searchAppointments(
//       profileId: profileId,
//       phone: phone,
//     );
//   }
//
//   @override
//   Future<Map<String, dynamic>> getProfile(String profileId) async {
//     return await _appwriteService.getProfile(profileId);
//   }
// }