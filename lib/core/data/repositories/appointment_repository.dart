// lib/core/data/repositories/appointment_repository.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/appointment_remote_datasource.dart';
import 'package:link_mita/core/data/datasource/services/error/failures.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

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
    int limit = 20,
  });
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
    int limit = 20,
  }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.searchAppointments(
        profileId: profileId,
        phone: phone,
        limit: limit,
      ),
    );
  }
}