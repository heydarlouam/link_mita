// lib/core/data/datasource/category_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/category_model.dart';
import 'package:link_mita/core/data/datasource/services/api_client.dart';
import 'package:link_mita/core/data/datasource/services/api_constant.dart';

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
  final ApiClient _apiClient;

  const CategoryRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<CategoryModel>> getCategories(String profileId) async {
    try {
      print('🔵 getCategories called with profileId: $profileId');

      final response = await _apiClient.getFikaro(
        endpoint: ApiConstant.profileCategories,
        queryParameters: {
          'filter[profiles_id]': profileId, // ✅ استفاده از filter
          'is_active': 'true',
        },
        converter: (data) => data,
      );

      final List<dynamic> categoriesData = response['data'] ?? [];

      print('📦 Total categories: ${categoriesData.length}');

      return categoriesData
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ خطا در دریافت دسته‌بندی‌ها: $e');
      return [];
    }
  }

  @override
  Future<List<CategoryItemModel>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 20,
      }) async {
    try {
      final response = await _apiClient.getFikaro(
        endpoint: ApiConstant.categoryItems,
        queryParameters: {
          'filter[profile_categories_id]': categoryId, // ✅ استفاده از filter
          'is_active': 'true',
      //    'offset': offset.toString(),
          'limit': limit.toString(),
        },
        converter: (data) => data,
      );

      final List<dynamic> itemsData = response['data'] ?? [];

      print('📦 Total items from API: ${itemsData.length}');

      return itemsData
          .map((e) => CategoryItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ خطا در دریافت آیتم‌های دسته‌بندی: $e');
      return [];
    }
  }
}