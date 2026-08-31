// lib/core/data/services/appwrite_service.dart
import 'package:appwrite/appwrite.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/appointment_domain.dart';
import 'package:link_mita/core/data/models/appointment_models.dart';
import 'package:link_mita/core/data/models/working_hour_model.dart';
import 'package:shamsi_date/shamsi_date.dart';

@lazySingleton
class AppwriteService {
  late final Client _client;
  late final Databases _databases;

  static const String endpoint = 'https://p.tmapp.ir/v1';
  static const String projectId = '6a33c3ab002a69762b8d';
  static const String databaseId = '6a33c3d8002c94b1221a';
  static const String collectionId = 'profile_links';
  static const String collectionProfilesId = 'profiles';
  static const String collectionAppointmentsId = 'appointments';
  static const String categoriesCollection = 'profile_categories';
  static const String itemsCollection = 'category_items';
  static const String collectionWorkingHoursId = 'working_hours';

  AppwriteService() {
    _client = Client().setEndpoint(endpoint).setProject(projectId);
    _databases = Databases(_client);
  }

  Future<List<WorkingHour>> getWorkingHours(String profileId) async {
    try {

      final response = await _databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionWorkingHoursId,
        queries: [
          Query.equal('profile_id', profileId),
          Query.equal('is_active', 1),
        ],
      );


      if (response.documents.isEmpty) {

        return [];
      }

      final models = response.documents
          .map((doc) {

        return WorkingHourModel.fromJson(doc.data);
      })
          .toList();

      final result = models.map((model) => WorkingHour.fromModel(model)).toList();

      return result;
    } catch (e) {

      throw Exception('خطا در دریافت ساعات کاری: $e');
    }
  }


  Future<List<Appointment>> getAppointmentsByDate(
      String profileId,
      String date,
      ) async {
    try {
      List<AppointmentModel> allModels = [];
      String? cursor;
      bool hasMore = true;
      const int limit = 100;

      while (hasMore) {
        final queries = [
          Query.equal('profile_id', profileId),
          Query.equal('appointment_date_only', date),
          Query.limit(limit),
        ];

        if (cursor != null) {
          queries.add(Query.cursorAfter(cursor));
        }

        final result = await _databases.listDocuments(
          databaseId: databaseId,
          collectionId: collectionAppointmentsId,
          queries: queries,
        );

        final filteredDocs = result.documents.where((doc) {
          final status = doc.data['status'];
          if (status is List) {
            return status.contains('registered') ||
                status.contains('confirmed');
          }
          if (status is String) {
            return status == 'registered' || status == 'confirmed';
          }
          return false;
        }).toList();

        final models = filteredDocs
            .map((doc) => AppointmentModel.fromJson(doc.data))
            .toList();

        allModels.addAll(models);

        if (result.documents.length < limit) {
          hasMore = false;
        } else {
          cursor = result.documents.last.$id;
        }
      }

      return allModels
          .map((model) => Appointment.fromModel(model))
          .where((app) => app.isRegistered)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<Appointment> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDate,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    required int serviceDuration,
  }) async {
    final data = {
      'profile_id': profileId,
      'user_fullname': userFullname,
      'user_phone': userPhone,
      'appointment_date_only': appointmentDate,
      'appointment_time_start': appointmentTimeStart,
      'appointment_time_end': appointmentTimeEnd,
      'status': ['registered'],
      'service_duration': serviceDuration,
    };

    final response = await _databases.createDocument(
      databaseId: databaseId,
      collectionId: collectionAppointmentsId,
      documentId: ID.unique(),
      data: data,
    );

    final model = AppointmentModel.fromJson(response.data);
    return Appointment.fromModel(model);
  }

  // ============================================================
  // SEARCH APPOINTMENTS
  // ============================================================

  Future<List<Appointment>> searchAppointments({
    required String profileId,
    required String phone,
  }) async {
    try {
      List<AppointmentModel> allModels = [];
      String? cursor;
      bool hasMore = true;
      const int limit = 100;

      while (hasMore) {
        final queries = [
          Query.equal('profile_id', profileId),
          Query.equal('user_phone', phone),
          Query.orderDesc('appointment_date_only'),
          Query.orderDesc('appointment_time_start'),
          Query.limit(limit),
        ];

        if (cursor != null) {
          queries.add(Query.cursorAfter(cursor));
        }

        final result = await _databases.listDocuments(
          databaseId: databaseId,
          collectionId: collectionAppointmentsId,
          queries: queries,
        );

        final filteredDocs = result.documents.where((doc) {
          final status = doc.data['status'];
          if (status is List) {
            return status.contains('registered') ||
                status.contains('confirmed');
          }
          if (status is String) {
            return status == 'registered' || status == 'confirmed';
          }
          return false;
        }).toList();

        final models = filteredDocs
            .map((doc) => AppointmentModel.fromJson(doc.data))
            .toList();

        allModels.addAll(models);

        if (result.documents.length < limit) {
          hasMore = false;
        } else {
          cursor = result.documents.last.$id;
        }
      }

      return allModels
          .map((model) => Appointment.fromModel(model))
          .where((app) => app.isRegistered)
          .toList();
    } catch (e) {
      throw Exception('خطا در جستجوی رزروها: $e');
    }
  }

  // ============================================================
  // PROFILE
  // ============================================================

  // Future<Map<String, dynamic>> getProfile(String profileId) async {
  //   try {
  //     final result = await _databases.getDocument(
  //       databaseId: databaseId,
  //       collectionId: collectionProfilesId,
  //       documentId: profileId,
  //     );
  //     return result.data;
  //   } catch (e) {
  //     throw Exception('خطا در دریافت پروفایل: $e');
  //   }
  // }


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

    } catch (e) {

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

      return [];
    }
  }


  // ✅ متد getProfile برگرداندن Document.data به جای خود Document
  Future<Map<String, dynamic>> getProfiles(String profileId) async {
    try {
      final result = await _databases.getDocument(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        documentId: profileId,
      );
      return result.data; // ← برگرداندن data
    } catch (e) {
      throw Exception('خطا در دریافت پروفایل: $e');
    }
  }

  Future<Map<String, dynamic>> getMonthlyAppointments(
    String profileId,
    int year,
    int month,
  ) async {
    try {
      final jalaliMonth = Jalali(year, month, 1);
      final daysInMonth = jalaliMonth.monthLength;

      final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
      final endDate =
          '$year-${month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';

      List<Map<String, dynamic>> allDocuments = [];
      String? cursor;
      bool hasMore = true;
      const int limit = 100;

      while (hasMore) {
        final queries = [
          Query.equal('profile_id', profileId),
          Query.greaterThanEqual('appointment_date_only', startDate),
          Query.lessThanEqual('appointment_date_only', endDate),
          Query.orderAsc('appointment_date_only'),
          Query.orderAsc('appointment_time'),
          Query.limit(limit),
        ];

        if (cursor != null) {
          queries.add(Query.cursorAfter(cursor));
        }

        final result = await _databases.listDocuments(
          databaseId: databaseId,
          collectionId: collectionAppointmentsId,
          queries: queries,
        );

        final filteredDocs = result.documents.where((doc) {
          final status = doc.data['status'];
          if (status is List) {
            return status.contains('registered') ||
                status.contains('confirmed');
          }
          if (status is String) {
            return status == 'registered' || status == 'confirmed';
          }
          return false;
        }).toList();

        allDocuments.addAll(filteredDocs.map((e) => e.data).toList());

        if (result.documents.length < limit) {
          hasMore = false;
        } else {
          cursor = result.documents.last.$id;
        }
      }

      final grouped = <String, List<Map<String, dynamic>>>{};
      for (var doc in allDocuments) {
        final date = doc['appointment_date_only'] as String? ?? '';
        if (date.isNotEmpty) {
          if (!grouped.containsKey(date)) {
            grouped[date] = [];
          }
          grouped[date]!.add(doc);
        }
      }

      return {
        collectionAppointmentsId: allDocuments,
        'groupedByDate': grouped,
        'total': allDocuments.length,
      };
    } catch (e) {
      return {'error': 'خطا در دریافت رزروهای ماه: $e'};
    }
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForDate(
    String profileId,
    String date,
  ) async {
    try {
      List<Map<String, dynamic>> allDocuments = [];
      String? cursor;
      bool hasMore = true;
      const int limit = 100;

      while (hasMore) {
        final queries = [
          Query.equal('profile_id', profileId),
          Query.equal('appointment_date_only', date),
          Query.orderAsc('appointment_time'),
          Query.limit(limit),
        ];

        if (cursor != null) {
          queries.add(Query.cursorAfter(cursor));
        }

        final result = await _databases.listDocuments(
          databaseId: databaseId,
          collectionId: collectionAppointmentsId,
          queries: queries,
        );

        final filteredDocs = result.documents.where((doc) {
          final status = doc.data['status'];
          if (status is List) {
            return status.contains('registered') ||
                status.contains('confirmed');
          }
          if (status is String) {
            return status == 'registered' || status == 'confirmed';
          }
          return false;
        }).toList();

        allDocuments.addAll(filteredDocs.map((e) => e.data).toList());

        if (result.documents.length < limit) {
          hasMore = false;
        } else {
          cursor = result.documents.last.$id;
        }
      }

      return allDocuments;
    } catch (e) {
      throw Exception('خطا در دریافت رزروها: $e');
    }
  }


}
