// lib/core/data/datasource/visit_remote_datasource.dart
import 'package:injectable/injectable.dart';

import 'package:link_mita/core/data/datasource/services/supabase_service.dart';

abstract class VisitRemoteDataSource {
  Future<void> increaseVisit(String linkId);
}

@LazySingleton(as: VisitRemoteDataSource)
class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
  final SupabaseService _supabaseService;

  const VisitRemoteDataSourceImpl(this._supabaseService);

  @override
  Future<void> increaseVisit(String linkId) async {
    await _supabaseService.increaseVisit(linkId);
  }
}
// abstract class VisitRemoteDataSource {
//   Future<void> increaseVisit(String linkId);
// }
//
// @LazySingleton(as: VisitRemoteDataSource)
// class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const VisitRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<void> increaseVisit(String linkId) async {
//     // فقط بازدید رو افزایش بده، هیچ چیزی برنگردون
//     await _appwriteService.increaseVisit(linkId);
//   }
// }