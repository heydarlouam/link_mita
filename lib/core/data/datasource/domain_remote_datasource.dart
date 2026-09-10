// lib/core/data/datasource/domain_remote_datasource.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';
import 'package:link_mita/core/data/datasource/services/api_client.dart';
import 'package:link_mita/core/data/datasource/services/api_constant.dart';

abstract class DomainRemoteDataSource {
  Future<DomainResponseModel> sendDomainRequest(String domain);
  Future<DomainResponseModel> sendPathRequest(String path);
}

// ============================================================
// نسخه جدید (Fikaro) - فقط این یک نسخه فعال باشد
// ============================================================
@LazySingleton(as: DomainRemoteDataSource)
class DomainRemoteDataSourceImplFikaro implements DomainRemoteDataSource {
  final ApiClient apiClient;

  const DomainRemoteDataSourceImplFikaro(this.apiClient);

  @override
  Future<DomainResponseModel> sendDomainRequest(String domain) async {
    print('🌐 دریافت پروفایل با domain: $domain');

    try {
      final response = await apiClient.postFikaro(
        endpoint: ApiConstant.fnGetProfile,
        data: {'domain_url': domain},
        converter: (e) => DomainResponseModel.fromJson(e),
      );

      final profileData = response.data['profile'] as Map<String, dynamic>?;

      print('✅ پروفایل با domain پیدا شد');
      if (profileData != null) {
        print('👤 نام: ${profileData['fullname']}');
        print('📊 بازدید: ${profileData['visit']}');
      }

      return response;
    } catch (e) {
      print('❌ خطا در دریافت با domain: $e');
      rethrow;
    }
  }

  @override
  Future<DomainResponseModel> sendPathRequest(String path) async {
    print('🔗 دریافت پروفایل با path: $path');

    try {
      final response = await apiClient.postFikaro(
        endpoint: ApiConstant.fnGetProfile,
        data: {'path_url': path},
        converter: (e) => DomainResponseModel.fromJson(e),
      );

      final profileData = response.data['profile'] as Map<String, dynamic>?;

      print('✅ پروفایل با path پیدا شد');
      if (profileData != null) {
        print('👤 نام: ${profileData['fullname']}');
        print('📊 بازدید: ${profileData['visit']}');
        print('🏷️ برند: ${profileData['brand_name']}');

        final bankCards = profileData['bank_cards'] as List?;
        if (bankCards != null && bankCards.isNotEmpty) {
          print('💳 تعداد کارت‌های بانکی: ${bankCards.length}');
        }
      }

      return response;
    } catch (e) {
      print('❌ خطا در دریافت با path: $e');
      rethrow;
    }
  }
}