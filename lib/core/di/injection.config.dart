// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:flutter/material.dart' as _i409;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../data/datasource/appointment_remote_datasource.dart' as _i410;
import '../data/datasource/category_remote_datasource.dart' as _i1005;
import '../data/datasource/domain_remote_datasource.dart' as _i701;
import '../data/datasource/services/appwrite_service.dart' as _i193;
import '../data/datasource/visit_remote_datasource.dart' as _i55;
import '../data/network/api_client.dart' as _i1013;
import '../data/repositories/appointment_repository.dart' as _i939;
import '../data/repositories/category_repository.dart' as _i136;
import '../data/repositories/domain_repository.dart' as _i167;
import '../data/repositories/visit_repository.dart' as _i435;
import '../presentation/home/profile/all_links/bloc/visit_bloc.dart' as _i663;
import '../presentation/home/profile/bloc_profile/profile_bloc.dart' as _i610;
import '../presentation/home/profile/category/bottom_sheet_appointment/appointment_bottom_sheet.dart'
    as _i587;
import '../presentation/home/profile/category/bottom_sheet_appointment/bloc/appointment_bloc.dart'
    as _i405;
import '../presentation/home/profile/category/bottom_sheet_appointment/time_slot_service.dart'
    as _i739;
import '../presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_bloc.dart'
    as _i9;
import 'core_injection.dart' as _i331;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final coreInjectionModule = _$CoreInjectionModule();
    gh.lazySingleton<_i1013.ApiClient>(() => coreInjectionModule.apiClient);
    gh.lazySingleton<_i193.AppwriteService>(() => _i193.AppwriteService());
    gh.lazySingleton<_i739.TimeSlotService>(() => _i739.TimeSlotService());
    gh.lazySingleton<_i410.AppointmentRemoteDataSource>(() =>
        _i410.AppointmentRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
    gh.factory<_i587.AppointmentBottomSheet>(() => _i587.AppointmentBottomSheet(
          key: gh<_i409.Key>(),
          profileId: gh<String>(),
        ));
    gh.lazySingleton<_i1005.CategoryRemoteDataSource>(
        () => _i1005.CategoryRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
    gh.lazySingleton<_i55.VisitRemoteDataSource>(
        () => _i55.VisitRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
    // gh.lazySingleton<_i701.DomainRemoteDataSource>(
    //     () => _i701.DomainRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
    gh.lazySingleton<_i701.DomainRemoteDataSource>(
            () => _i701.DomainRemoteDataSourceImplFikaro(gh<_i1013.ApiClient>()));
    gh.lazySingleton<_i136.CategoryRepository>(() =>
        _i136.CategoryRepositoryImpl(gh<_i1005.CategoryRemoteDataSource>()));
    gh.lazySingleton<_i167.DomainRepository>(
        () => _i167.DomainRepositoryImpl(gh<_i701.DomainRemoteDataSource>()));
    gh.factory<_i610.ProfileBloc>(
        () => _i610.ProfileBloc(gh<_i167.DomainRepository>()));
    gh.lazySingleton<_i939.AppointmentRepository>(() =>
        _i939.AppointmentRepositoryImpl(
            gh<_i410.AppointmentRemoteDataSource>()));
    gh.factory<_i9.CategoryBloc>(
        () => _i9.CategoryBloc(gh<_i136.CategoryRepository>()));
    gh.lazySingleton<_i435.VisitRepository>(
        () => _i435.VisitRepositoryImpl(gh<_i55.VisitRemoteDataSource>()));
    gh.factory<_i663.VisitBloc>(
        () => _i663.VisitBloc(gh<_i435.VisitRepository>()));
    gh.factory<_i405.AppointmentBloc>(() => _i405.AppointmentBloc(
          gh<_i939.AppointmentRepository>(),
          gh<_i739.TimeSlotService>(),
        ));
    return this;
  }
}

class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
