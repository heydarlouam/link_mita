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