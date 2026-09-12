
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';

import 'package:link_mita/core/data/datasource/services/supabase_service.dart';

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
    print('🟡 sendDomainRequest called with: $domain');
    try {
      final profile = await _supabaseService.getProfile(domainUrl: domain);
      print('✅ Domain profile received');
      return DomainResponseModel(
        type: 'domain',
        value: domain,
        data: {'profile': profile},  // ⬅️ تغییر اصلی
        statusCode: 200,
        isSuccess: true,
      );
    } catch (e) {
      print('❌ sendDomainRequest error: $e');
      return DomainResponseModel(
        type: 'domain',
        value: domain,
        data: {'profile': null, 'error': e.toString()},  // ⬅️ تغییر اصلی
        statusCode: 404,
        isSuccess: false,
      );
    }
  }

  @override
  Future<DomainResponseModel> sendPathRequest(String path) async {
    print('🟡 sendPathRequest called with: $path');
    try {
      final profile = await _supabaseService.getProfile(pathUrl: path);
      print('✅ Path profile received');
      print('✅ Path profile received +${profile.toString()}');
      return DomainResponseModel(
        type: 'path',
        value: path,
        data: {'profile': profile},  // ⬅️ تغییر اصلی
        statusCode: 200,
        isSuccess: true,
      );
    } catch (e) {
      print('❌ sendPathRequest error: $e');
      return DomainResponseModel(
        type: 'path',
        value: path,
        data: {'profile': null, 'error': e.toString()},  // ⬅️ تغییر اصلی
        statusCode: 404,
        isSuccess: false,
      );
    }
  }
}
// abstract class DomainRemoteDataSource {
//   Future<DomainResponseModel> sendDomainRequest(String domain);
//   Future<DomainResponseModel> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRemoteDataSource)
// class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
//   final SupabaseService _supabaseService;
//
//   const DomainRemoteDataSourceImpl(this._supabaseService);
//
//   @override
//   Future<DomainResponseModel> sendDomainRequest(String domain) async {
//     try {
//       final profile = await _supabaseService.getProfile(domainUrl: domain);
//       return DomainResponseModel(
//         type: 'domain',
//         value: domain,
//         data: profile,
//         statusCode: 200,
//         isSuccess: true,
//       );
//     } catch (e) {
//       return DomainResponseModel(
//         type: 'domain',
//         value: domain,
//         data: {'error': e.toString()},
//         statusCode: 404,
//         isSuccess: false,
//       );
//     }
//   }
//
//   @override
//   Future<DomainResponseModel> sendPathRequest(String path) async {
//     try {
//       final profile = await _supabaseService.getProfile(pathUrl: path);
//       return DomainResponseModel(
//         type: 'path',
//         value: path,
//         data: profile,
//         statusCode: 200,
//         isSuccess: true,
//       );
//     } catch (e) {
//       return DomainResponseModel(
//         type: 'path',
//         value: path,
//         data: {'error': e.toString()},
//         statusCode: 404,
//         isSuccess: false,
//       );
//     }
//   }
// }
// abstract class DomainRemoteDataSource {
//   Future<DomainResponseModel> sendDomainRequest(String domain);
//   Future<DomainResponseModel> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRemoteDataSource)
// class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
//   final SupabaseService _supabaseService;
//
//   const DomainRemoteDataSourceImpl(this._supabaseService);
//
//   @override
//   Future<DomainResponseModel> sendDomainRequest(String domain) async {
//     try {
//       final profile = await _supabaseService.getProfile(domainUrl: domain);
//
//       return DomainResponseModel(
//         type: 'domain',
//         value: domain,
//         data: profile,
//         statusCode: 200,
//         isSuccess: true,
//       );
//     } catch (e) {
//       return DomainResponseModel(
//         type: 'domain',
//         value: domain,
//         data: {'error': e.toString()},
//         statusCode: 404,
//         isSuccess: false,
//       );
//     }
//   }
//
//   @override
//   Future<DomainResponseModel> sendPathRequest(String path) async {
//     try {
//       final profile = await _supabaseService.getProfile(pathUrl: path);
//
//       return DomainResponseModel(
//         type: 'path',
//         value: path,
//         data: profile,
//         statusCode: 200,
//         isSuccess: true,
//       );
//     } catch (e) {
//       return DomainResponseModel(
//         type: 'path',
//         value: path,
//         data: {'error': e.toString()},
//         statusCode: 404,
//         isSuccess: false,
//       );
//     }
//   }
// }
//
// abstract class DomainRemoteDataSource {
//   Future<DomainResponseModel> sendDomainRequest(String domain);
//   Future<DomainResponseModel> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRemoteDataSource)  // ← این annotation مهم است
// class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
//   final ApiClient apiClient;
//
//   const DomainRemoteDataSourceImpl(this.apiClient);
//
//   @override
//   Future<DomainResponseModel> sendDomainRequest(String domain) {
//
//    // print('az domain mizaneh');
//     print(domain);
//     return apiClient.postTM(
//       ApiConstant.executions,
//       data: {'domain': domain},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
//
//   @override
//   Future<DomainResponseModel> sendPathRequest(String path) {
//
//   //  print('az path mizaneh');
//     print(path);
//     return apiClient.postTM(
//
//       ApiConstant.executions,
//       data: {'path': path},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
// }