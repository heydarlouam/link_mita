

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../datasource/appointment_remote_datasource.dart';
import '../error/failures.dart';
import '../models/appointment_domain.dart';
import '../util/repository_util.dart';

abstract class AppointmentRepository {
  Future<Either<Failure, List<WorkingHour>>> getWorkingHours(String profileId);
  Future<Either<Failure, List<Appointment>>> getAppointmentsByDate(
      String profileId,
      String date,
      );
  Future<Either<Failure, Appointment>> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  });
  Future<Either<Failure, List<Appointment>>> searchAppointments({
    required String profileId,
    required String phone,
    int offset,
    int limit,
  });
  Future<Either<Failure, Map<String, dynamic>>> getProfile(String profileId);
}
@LazySingleton(as: AppointmentRepository)
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource _remoteDataSource;

  const AppointmentRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<WorkingHour>>> getWorkingHours(
      String profileId,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getWorkingHours(profileId),
    );
  }

  @override
  Future<Either<Failure, List<Appointment>>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getAppointmentsByDate(profileId, date),
    );
  }

  @override
  Future<Either<Failure, Appointment>> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.createAppointment(
        profileId: profileId,
        userFullname: userFullname,
        userPhone: userPhone,
        appointmentDate: appointmentDate,
        appointmentTimeStart: appointmentTimeStart,
        appointmentTimeEnd: appointmentTimeEnd,
        serviceDuration: serviceDuration,
      ),
    );
  }

  @override
  Future<Either<Failure, List<Appointment>>> searchAppointments({
    required String profileId,
    required String phone,
    int offset = 0,
    int limit = 10,
  }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.searchAppointments(
        profileId: profileId,
        phone: phone,
        offset: offset,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getProfile(
      String profileId,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getProfile(profileId),
    );
  }
}