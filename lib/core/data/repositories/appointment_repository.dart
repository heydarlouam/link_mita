// lib/core/data/repositories/appointment_repository.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/appointment_remote_datasource.dart';
import 'package:link_mita/core/data/error/failures.dart';
import 'package:link_mita/core/data/models/appointment_model.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

abstract class AppointmentRepository {
  Future<Either<Failure, Map<String, dynamic>>> getProfile(String profileId);

  Future<Either<Failure, Map<String, dynamic>>> getMonthlyAppointments(
      String profileId,
      int year,
      int month,
      );

  Future<Either<Failure, List<AppointmentModel>>> getAppointmentsForDate(
      String profileId,
      String date,
      );

  Future<Either<Failure, AvailableSlotsResponse>> getAvailableSlots(
      String profileId,
      String date,
      );

  Future<Either<Failure, CreateAppointmentResponse>> createAppointment({
    required String profileId,
    required String fullname,
    required String phone,
    required String date,
    required String time,
  });

  // ✅ اضافه کردن متد جستجو
  Future<Either<Failure, List<AppointmentModel>>> searchAppointments({
    required String profileId,
    required String phone,
  });
}

@LazySingleton(as: AppointmentRepository)
class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource _remoteDataSource;

  const AppointmentRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, Map<String, dynamic>>> getProfile(
      String profileId,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getProfile(profileId),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getMonthlyAppointments(
      String profileId,
      int year,
      int month,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getMonthlyAppointments(
        profileId,
        year,
        month,
      ),
    );
  }

  @override
  Future<Either<Failure, List<AppointmentModel>>> getAppointmentsForDate(
      String profileId,
      String date,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getAppointmentsForDate(
        profileId,
        date,
      ),
    );
  }

  @override
  Future<Either<Failure, AvailableSlotsResponse>> getAvailableSlots(
      String profileId,
      String date,
      ) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getAvailableSlots(
        profileId,
        date,
      ),
    );
  }

  @override
  Future<Either<Failure, CreateAppointmentResponse>> createAppointment({
    required String profileId,
    required String fullname,
    required String phone,
    required String date,
    required String time,
  }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.createAppointment(
        profileId: profileId,
        fullname: fullname,
        phone: phone,
        date: date,
        time: time,
      ),
    );
  }

  @override
  Future<Either<Failure, List<AppointmentModel>>> searchAppointments({
    required String profileId,
    required String phone,
  }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.searchAppointments(
        profileId: profileId,
        phone: phone,
      ),
    );
  }
}
