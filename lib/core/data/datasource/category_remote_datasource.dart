// lib/core/data/datasource/category_remote_datasource.dart
import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
import 'package:link_mita/core/data/models/category_model.dart';


// lib/core/data/datasource/category_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/supabase_service.dart';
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
  final SupabaseService _supabaseService;

  const CategoryRemoteDataSourceImpl(this._supabaseService);

  @override
  Future<List<CategoryModel>> getCategories(String profileId) async {
    // در initState یا هر جا که CategoryBloc صدا زده می‌شه
    print('🟠 PageTypeSection profileId: $profileId');
    final data = await _supabaseService.getCategories(profileId);
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  @override
  Future<List<CategoryItemModel>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 10,
      }) async {

    final data = await _supabaseService.getCategoryItems(
      categoryId,
      offset: offset,
      limit: limit,
    );
    return data.map((e) => CategoryItemModel.fromJson(e)).toList();
  }
}
// abstract class CategoryRemoteDataSource {
//   Future<List<CategoryModel>> getCategories(String profileId);
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset,
//         int limit,
//       });
// }
//
// @LazySingleton(as: CategoryRemoteDataSource)
// class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const CategoryRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<List<CategoryModel>> getCategories(String profileId) async {
//     final data = await _appwriteService.getCategories(profileId);
//     return data.map((e) => CategoryModel.fromJson(e)).toList();
//   }
//
//   @override
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     final data = await _appwriteService.getCategoryItems(
//       categoryId,
//       offset: offset,
//       limit: limit,
//     );
//     return data.map((e) => CategoryItemModel.fromJson(e)).toList();
//   }
// }