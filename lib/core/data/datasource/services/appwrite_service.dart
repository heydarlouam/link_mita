// lib/core/data/services/appwrite_service.dart
import 'package:appwrite/appwrite.dart';
import 'package:injectable/injectable.dart';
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

  AppwriteService() {
    _client = Client().setEndpoint(endpoint).setProject(projectId);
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


  // ✅ متد getProfile برگرداندن Document.data به جای خود Document
  Future<Map<String, dynamic>> getProfile(String profileId) async {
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

  Future<Map<String, dynamic>> getAvailableSlots(
    String profileId,
    String date,
  ) async {
    try {
      // ✅ استفاده از getProfile که حالا Map برمی‌گرداند
      final profile = await getProfile(profileId);

      if (!(profile['is_active_reserve'] ?? false)) {
        return {'error': 'سیستم رزرو غیرفعال است'};
      }

      final dateTime = DateTime.parse(date);
      final dayName = _getDayName(dateTime);
      final workDays = List<String>.from(profile['work_days'] ?? []);

      if (!workDays.contains(dayName)) {
        return {'error': 'این روز تعطیل است'};
      }

      final appointments = await getAppointmentsForDate(profileId, date);

      final startTime = profile['work_start_time'] ?? '09:00';
      final endTime = profile['work_end_time'] ?? '18:00';

      dynamic slotDurationDynamic = profile['slot_duration'] ?? 1;
      int slotDuration;
      if (slotDurationDynamic is String) {
        slotDuration = int.tryParse(slotDurationDynamic) ?? 1;
      } else if (slotDurationDynamic is int) {
        slotDuration = slotDurationDynamic;
      } else {
        slotDuration = 1;
      }

      final allSlots = _generateTimeSlots(startTime, endTime, slotDuration);
      final bookedSlots = appointments
          .map((doc) => doc['appointment_time'] as String)
          .toList();
      final availableSlots = allSlots
          .where((slot) => !bookedSlots.contains(slot))
          .toList();

      return {
        'availableSlots': availableSlots,
        'allSlots': allSlots,
        'bookedSlots': bookedSlots,
        'workStart': startTime,
        'workEnd': endTime,
        'slotDuration': slotDuration,
        'profile': profile,
      };
    } catch (e) {
      return {'error': 'خطا: $e'};
    }
  }

  Future<Map<String, dynamic>> createAppointment({
    required String profileId,
    required String fullname,
    required String phone,
    required String date,
    required String time,
  }) async {
    try {
      final availability = await getAvailableSlots(profileId, date);
      if (availability.containsKey('error')) {
        return {'error': availability['error']};
      }

      final availableSlots = List<String>.from(
        availability['availableSlots'] ?? [],
      );
      if (!availableSlots.contains(time)) {
        return {'error': 'این زمان قبلاً رزرو شده است'};
      }

      final dateTime = DateTime.parse('$date $time:00.000Z');
      final appointment = await _databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionAppointmentsId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'user_fullname': fullname,
          'user_phone': phone,
          'appointment_date': dateTime.toIso8601String(),
          'appointment_date_only': date,
          'appointment_time': time,
          'status': ['registered'],
        },
      );

      return {'success': true, 'appointment': appointment.data};
    } catch (e) {
      return {'error': 'خطا در ثبت رزرو: $e'};
    }
  }

  // متدهای کمکی
  String _getDayName(DateTime date) {
    const days = [
      'saturday',
      'sunday',
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
    ];
    return days[date.weekday % 7];
  }

  List<String> _generateTimeSlots(
    String startTime,
    String endTime,
    int slotDuration,
  ) {
    final slots = <String>[];
    final startMinutes = _parseTimeToMinutes(startTime);
    final endMinutes = _parseTimeToMinutes(endTime);

    int current = startMinutes;
    while (current < endMinutes) {
      final hours = current ~/ 60;
      final minutes = current % 60;
      final timeString =
          '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
      slots.add(timeString);
      current += slotDuration * 60;
    }
    return slots;
  }

  int _parseTimeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  // ✅ متد جستجوی رزروها بر اساس شماره تلفن

  Future<List<Map<String, dynamic>>> searchAppointments({
    required String profileId,
    required String phone,
  }) async {
    try {
      List<Map<String, dynamic>> allDocuments = [];
      String? cursor;
      bool hasMore = true;
      const int limit = 100;

      while (hasMore) {
        final queries = [
          Query.equal('profile_id', profileId),
          Query.equal('user_phone', phone),
          Query.orderDesc('appointment_date_only'),
          Query.orderDesc('appointment_time'),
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
      throw Exception('خطا در جستجوی رزروها: $e');
    }
  }
}
