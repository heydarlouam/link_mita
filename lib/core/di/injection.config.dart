// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../data/datasource/home_remote_datasource.dart' as _i724;
import '../data/network/api_client.dart' as _i1013;
import '../data/repositories/home_repository.dart' as _i116;
import '../presentation/home/bloc/home_bloc.dart' as _i355;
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
    gh.lazySingleton<_i724.HomeRemoteDataSource>(
        () => _i724.HomeRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
    gh.lazySingleton<_i116.HomeRepository>(
        () => _i116.HomeRepositoryImpl(gh<_i724.HomeRemoteDataSource>()));
    gh.factory<_i355.HomeBloc>(
        () => _i355.HomeBloc(gh<_i116.HomeRepository>()));
    return this;
  }
}

class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
