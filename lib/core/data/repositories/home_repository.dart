import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/error/failures.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

import '../datasource/home_remote_datasource.dart';
import '../models/home_response_model.dart';

abstract class HomeRepository {
  Future<Either<Failure, HomeResponseModel>> getData();
}

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  const HomeRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, HomeResponseModel>> getData() async {
    return RepositoryUtil.catchOrThrow(body: () async {
      return await remoteDataSource.getData();
    });
  }
}