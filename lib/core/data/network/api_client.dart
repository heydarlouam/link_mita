import 'package:dio/dio.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:link_mita/core/data/util/data_source_util.dart';
import 'package:link_mita/core/data/util/isolate_parser.dart';

typedef ResponseConverter<T> = T Function(dynamic response);

class ApiClient {

  late Dio _tmDio; // Dio جدید برای TM API

  ApiClient() {

    _tmDio = _createTMDio(); // Dio مخصوص TM
  }






  Dio _createTMDio() {
    const baseUrl = 'https://api.p.tmapp.ir/executions';

    final dio = Dio()
      ..options = BaseOptions(
        baseUrl: baseUrl,
        headers: {

          'Content-Type': 'application/json',
          'X-Appwrite-Project': '6a33c3ab002a69762b8d',
          'X-Appwrite-Key': 'standard_53bd34ab07a4b84de782759cf6a226866b0bbc4a8ae5f82f001a485c034a75e29ffdcab39c98b2f72e5f09cded878d8967fee2e4be1737748fe0ae577dcda11724fdcdf15f8318b3af3479cd9f1a4fe90513af4f83c10e529564fc755e97e4c038bc97c20e4527cf833e55d7c0136cc00cf9109f1fa27d46b6257a7f6a4a0a06',
        },
      )
      ..interceptors.addAll([
        if (kDebugMode) HttpFormatter(),
      ]);

    return dio;
  }

  Future<T> postTM<T>(
      String url, {
        required Map<String, dynamic> data,
        required ResponseConverter<T> converter,
        bool newIsolate = true,
      }) async {
    return DataSourceUtil.dioCatchOrThrow(() async {
      Response response = await _tmDio.post(
        url,
        data: data,
      );

      final useIsolate = !kIsWeb && newIsolate;

      if (!useIsolate) {
        return converter(response.data);
      }

      final isolateParse = IsolateParser<T>(
        response.data as Map<String, dynamic>,
        converter,
      );
      return await isolateParse.parseInBackground();
    });
  }




}