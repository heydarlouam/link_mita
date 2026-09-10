import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/domain_remote_datasource.dart';
import 'package:link_mita/core/data/datasource/services/error/failures.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

abstract class DomainRepository {
  Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain);
  Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path);
}

@LazySingleton(as: DomainRepository)  // ← این annotation مهم است
class DomainRepositoryImpl implements DomainRepository {
  final DomainRemoteDataSource remoteDataSource;

  const DomainRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain) async {
    return RepositoryUtil.catchOrThrow(
      body: () => remoteDataSource.sendDomainRequest(domain),
    );
  }

  @override
  Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path) async {
    return RepositoryUtil.catchOrThrow(
      body: () => remoteDataSource.sendPathRequest(path),
    );
  }
}