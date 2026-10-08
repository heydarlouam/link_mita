import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';

import 'package:link_mita/core/data/datasource/services/supabase_service.dart';
import 'package:flutter/foundation.dart';

abstract class DomainRemoteDataSource {
  Future<DomainResponseModel> sendDomainRequest(String domain);
  Future<DomainResponseModel> sendPathRequest(String path);
}

@LazySingleton(as: DomainRemoteDataSource)
class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
  final SupabaseService _supabaseService;

  const DomainRemoteDataSourceImpl(this._supabaseService);

  @override
  Future<DomainResponseModel> sendDomainRequest(String domain) async {
    debugPrint('🟡 sendDomainRequest called with: $domain');
    try {
      final profile = await _supabaseService.getProfile(domainUrl: domain);
      debugPrint('✅ Domain profile received');
      return DomainResponseModel(
        type: 'domain',
        value: domain,
        data: {'profile': profile}, // ⬅️ تغییر اصلی
        statusCode: 200,
        isSuccess: true,
      );
    } catch (e) {
      debugPrint('❌ sendDomainRequest error: $e');
      return DomainResponseModel(
        type: 'domain',
        value: domain,
        data: {'profile': null, 'error': e.toString()}, // ⬅️ تغییر اصلی
        statusCode: 404,
        isSuccess: false,
      );
    }
  }

  @override
  Future<DomainResponseModel> sendPathRequest(String path) async {
    debugPrint('🟡 sendPathRequest called with: $path');
    try {
      final profile = await _supabaseService.getProfile(pathUrl: path);
      debugPrint('✅ Path profile received');
      debugPrint('✅ Path profile received +${profile.toString()}');
      return DomainResponseModel(
        type: 'path',
        value: path,
        data: {'profile': profile}, // ⬅️ تغییر اصلی
        statusCode: 200,
        isSuccess: true,
      );
    } catch (e) {
      debugPrint('❌ sendPathRequest error: $e');
      return DomainResponseModel(
        type: 'path',
        value: path,
        data: {'profile': null, 'error': e.toString()}, // ⬅️ تغییر اصلی
        statusCode: 404,
        isSuccess: false,
      );
    }
  }
}
