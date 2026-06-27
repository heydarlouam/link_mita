// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../data/datasource/domain_remote_datasource.dart' as _i701;
import '../data/network/api_client.dart' as _i1013;
import '../data/repositories/domain_repository.dart' as _i167;
import '../presentation/home/bloc/profile_bloc.dart' as _i631;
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
    gh.lazySingleton<_i701.DomainRemoteDataSource>(
        () => _i701.DomainRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
    gh.lazySingleton<_i167.DomainRepository>(
        () => _i167.DomainRepositoryImpl(gh<_i701.DomainRemoteDataSource>()));
    gh.factory<_i631.ProfileBloc>(
        () => _i631.ProfileBloc(gh<_i167.DomainRepository>()));
    return this;
  }
}

class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
