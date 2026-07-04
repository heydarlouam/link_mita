// lib/core/data/datasource/appointment_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
import 'package:link_mita/core/data/models/appointment_model.dart';

abstract class AppointmentRemoteDataSource {
  Future<Map<String, dynamic>> getProfile(String profileId);

  Future<Map<String, dynamic>> getMonthlyAppointments(
      String profileId,
      int year,
      int month,
      );

  Future<List<AppointmentModel>> getAppointmentsForDate(
      String profileId,
      String date,
      );

  Future<AvailableSlotsResponse> getAvailableSlots(
      String profileId,
      String date,
      );

  Future<CreateAppointmentResponse> createAppointment({
    required String profileId,
    required String fullname,
    required String phone,
    required String date,
    required String time,
  });

  // ✅ اضافه کردن متد جستجو
  Future<List<AppointmentModel>> searchAppointments({
    required String profileId,
    required String phone,
  });
}

@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final AppwriteService _appwriteService;

  const AppointmentRemoteDataSourceImpl(this._appwriteService);

  @override
  Future<Map<String, dynamic>> getProfile(String profileId) async {
    return await _appwriteService.getProfile(profileId);
  }

  @override
  Future<Map<String, dynamic>> getMonthlyAppointments(
      String profileId,
      int year,
      int month,
      ) async {
    return await _appwriteService.getMonthlyAppointments(
      profileId,
      year,
      month,
    );
  }

  @override
  Future<List<AppointmentModel>> getAppointmentsForDate(
      String profileId,
      String date,
      ) async {
    final result = await _appwriteService.getAppointmentsForDate(
      profileId,
      date,
    );
    return result.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  @override
  Future<AvailableSlotsResponse> getAvailableSlots(
      String profileId,
      String date,
      ) async {
    final result = await _appwriteService.getAvailableSlots(
      profileId,
      date,
    );
    return AvailableSlotsResponse.fromJson(result);
  }

  @override
  Future<CreateAppointmentResponse> createAppointment({
    required String profileId,
    required String fullname,
    required String phone,
    required String date,
    required String time,
  }) async {
    final result = await _appwriteService.createAppointment(
      profileId: profileId,
      fullname: fullname,
      phone: phone,
      date: date,
      time: time,
    );
    return CreateAppointmentResponse.fromJson(result);
  }

  @override
  Future<List<AppointmentModel>> searchAppointments({
    required String profileId,
    required String phone,
  }) async {
    final result = await _appwriteService.searchAppointments(
      profileId: profileId,
      phone: phone,
    );
    return result.map((e) => AppointmentModel.fromJson(e)).toList();
  }
}
