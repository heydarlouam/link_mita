// lib/core/data/datasource/category_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
import 'package:link_mita/core/data/models/category_model.dart';

abstract class CategoryRemoteDataSource {
  Future<List<CategoryModel>> getCategories(String profileId);
  Future<List<CategoryItemModel>> getCategoryItems(
      String categoryId, {
        int offset,
        int limit,
      });
}

@LazySingleton(as: CategoryRemoteDataSource)
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final AppwriteService _appwriteService;

  const CategoryRemoteDataSourceImpl(this._appwriteService);

  @override
  Future<List<CategoryModel>> getCategories(String profileId) async {
    final data = await _appwriteService.getCategories(profileId);
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  @override
  Future<List<CategoryItemModel>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 10,
      }) async {
    final data = await _appwriteService.getCategoryItems(
      categoryId,
      offset: offset,
      limit: limit,
    );
    return data.map((e) => CategoryItemModel.fromJson(e)).toList();
  }
}