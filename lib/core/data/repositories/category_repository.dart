// lib/core/data/repositories/category_repository.dart
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/category_remote_datasource.dart';
import 'package:link_mita/core/data/datasource/services/error/failures.dart';

import 'package:link_mita/core/data/models/category_model.dart';
import 'package:link_mita/core/data/util/repository_util.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<CategoryModel>>> getCategories(String profileId);
  Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
      String categoryId, {
        int offset,
        int limit,
      });
}

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource _remoteDataSource;

  const CategoryRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories(
      String profileId) async {
    print(profileId);
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getCategories(profileId),
    );
  }

  @override
  Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 20,
      }) async {
    return RepositoryUtil.catchOrThrow(
      body: () => _remoteDataSource.getCategoryItems(
        categoryId,
        offset: offset,
        limit: limit,
      ),
    );
  }
}