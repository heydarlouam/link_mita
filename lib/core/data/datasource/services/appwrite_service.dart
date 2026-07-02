// lib/core/data/services/appwrite_service.dart
import 'package:appwrite/appwrite.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AppwriteService {
  late final Client _client;
  late final Databases _databases;

  static const String endpoint = 'https://p.tmapp.ir/v1';
  static const String projectId = '6a33c3ab002a69762b8d';
  static const String databaseId = '6a33c3d8002c94b1221a';
  static const String collectionId = 'profile_links';

  // کالکشن‌های جدید
  static const String categoriesCollection = 'profile_categories';
  static const String itemsCollection = 'category_items';

  AppwriteService() {
    _client = Client()
        .setEndpoint(endpoint)
        .setProject(projectId);
    _databases = Databases(_client);
  }

  Future<void> increaseVisit(String documentId) async {
    try {
      await _databases.incrementDocumentAttribute(
        databaseId: databaseId,
        collectionId: collectionId,
        documentId: documentId,
        attribute: 'visit',
        value: 1,
      );
    } on AppwriteException catch (e) {
      print('❌ Appwrite ERROR: ${e.message}');
    } catch (e) {
      print('❌ Unknown ERROR: $e');
    }
  }

  // متدهای جدید برای کالکشن‌ها
  Future<List<Map<String, dynamic>>> getCategories(String profileId) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: categoriesCollection,
        queries: [
          Query.equal('profile_id', profileId),
          Query.equal('is_active', true),
        ],
      );
      return response.documents.map((e) => e.data).toList();
    } catch (e) {
      print('❌ Error fetching categories: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCategoryItems(
      String categoryId, {
        int offset = 0,
        int limit = 10,
      }) async {
    try {
      final response = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: itemsCollection,
        queries: [
          Query.equal('profile_category_id', categoryId),
          Query.equal('is_active', true),
          Query.limit(limit),
          Query.offset(offset),
        ],
      );
      return response.documents.map((e) => e.data).toList();
    } catch (e) {
      print('❌ Error fetching category items: $e');
      return [];
    }
  }
}
// @lazySingleton
// class AppwriteService {
//   late final Client _client;
//   late final Databases _databases;
//
//   static const String endpoint = 'https://p.tmapp.ir/v1';
//   static const String projectId = '6a33c3ab002a69762b8d';
//   static const String databaseId = '6a33c3d8002c94b1221a';
//   static const String collectionId = 'profile_links';
//
//   AppwriteService() {
//     _client = Client()
//         .setEndpoint(endpoint)
//         .setProject(projectId);
//
//     _databases = Databases(_client);
//   }
//
//   Future<void> increaseVisit(String documentId) async {
//     try {
//       await _databases.incrementDocumentAttribute(
//         databaseId: databaseId,
//         collectionId: collectionId,
//         documentId: documentId,
//         attribute: 'visit',
//         value: 1,
//       );
//       print('✅ Visit increased for: $documentId');
//     } on AppwriteException catch (e) {
//       print('❌ Appwrite ERROR: ${e.message}');
//     } catch (e) {
//       print('❌ Unknown ERROR: $e');
//     }
//   }
// }