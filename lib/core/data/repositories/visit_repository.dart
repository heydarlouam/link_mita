// lib/core/data/repositories/visit_repository.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/visit_remote_datasource.dart';
import 'package:link_mita/core/data/datasource/services/error/failures.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

abstract class VisitRepository {
  Future<Either<Failure, void>> increaseVisit(String linkId);
}

@LazySingleton(as: VisitRepository)
class VisitRepositoryImpl implements VisitRepository {
  final VisitRemoteDataSource remoteDataSource;

  const VisitRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, void>> increaseVisit(String linkId) async {
    return RepositoryUtil.catchOrThrow(
      body: () => remoteDataSource.increaseVisit(linkId),
    );
  }
}