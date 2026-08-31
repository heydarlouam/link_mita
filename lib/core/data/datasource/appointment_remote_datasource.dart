

import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
import '../models/appointment_domain.dart';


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
  });
  // Future<Map<String, dynamic>> getProfile(String profileId);
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final AppwriteService _appwriteService;

  const AppointmentRemoteDataSourceImpl(this._appwriteService);

  @override
  Future<List<WorkingHour>> getWorkingHours(String profileId) async {
    return await _appwriteService.getWorkingHours(profileId);
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    return await _appwriteService.getAppointmentsByDate(profileId, date);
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
    return await _appwriteService.createAppointment(
      profileId: profileId,
      userFullname: userFullname,
      userPhone: userPhone,
      appointmentDate: appointmentDate,
      appointmentTimeStart: appointmentTimeStart,
      appointmentTimeEnd: appointmentTimeEnd,
      serviceDuration: serviceDuration,
    );
  }

  @override
  Future<List<Appointment>> searchAppointments({
    required String profileId,
    required String phone,
  }) async {
    return await _appwriteService.searchAppointments(
      profileId: profileId,
      phone: phone,
    );
  }

  // @override
  // Future<Map<String, dynamic>> getProfile(String profileId) async {
  //   return await _appwriteService.getProfile(profileId);
  // }
}