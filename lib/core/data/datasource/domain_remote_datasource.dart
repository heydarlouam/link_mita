
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';
import 'package:link_mita/core/data/network/api_client.dart';
import 'package:link_mita/core/data/network/api_constant.dart';

abstract class DomainRemoteDataSource {
  Future<DomainResponseModel> sendDomainRequest(String domain);
  Future<DomainResponseModel> sendPathRequest(String path);
}

@LazySingleton(as: DomainRemoteDataSource)  // ← این annotation مهم است
class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
  final ApiClient apiClient;

  const DomainRemoteDataSourceImpl(this.apiClient);

  @override
  Future<DomainResponseModel> sendDomainRequest(String domain) {

   // print('az domain mizaneh');
    print(domain);
    return apiClient.postTM(
      ApiConstant.executions,
      data: {'domain': domain},
      converter: (e) => DomainResponseModel.fromJson(e),
    );
  }

  @override
  Future<DomainResponseModel> sendPathRequest(String path) {

  //  print('az path mizaneh');
    print(path);
    return apiClient.postTM(

      ApiConstant.executions,
      data: {'path': path},
      converter: (e) => DomainResponseModel.fromJson(e),
    );
  }
}