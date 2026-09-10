// lib/core/data/datasource/visit_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/api_client.dart';


abstract class VisitRemoteDataSource {
  Future<void> increaseVisit(String linkId);
}

@LazySingleton(as: VisitRemoteDataSource)
class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
  final ApiClient _apiClient;

  const VisitRemoteDataSourceImpl(this._apiClient);

  @override
  Future<void> increaseVisit(String linkId) async {
    try {
      // ارسال درخواست POST به endpoint جدید با بدنه شامل id
      final response = await _apiClient.postFikaro(
        endpoint: '/fn/visitpl', // آدرس صحیح
        data: {
          'id': linkId,
        },
        converter: (data) => data,
      );

      // لاگ موفقیت
      if (response['success'] == true) {
        print('✅ بازدید با موفقیت ثبت شد: $linkId');
        print('📊 تعداد بازدید جدید: ${response['visit']}');
      } else {
        print('⚠️ ثبت بازدید ناموفق: ${response['message']}');
      }
    } catch (e) {
      print('❌ خطا در افزایش بازدید: $e');
      // می‌توانید خطا را دوباره پرتاب کنید یا مدیریت کنید
      rethrow;
    }
  }
}