// lib/core/data/network/api_client.dart
import 'package:dio/dio.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:link_mita/core/data/util/data_source_util.dart';
import 'package:link_mita/core/data/util/isolate_parser.dart';
import 'api_constant.dart';

typedef ResponseConverter<T> = T Function(dynamic response);

class ApiClient {

  late Dio _fikaroDio;

  static const String _fikaroApiKey =
      'apck_pub_38bbaed177e72631b1e79ec8ebe2c9629b8dcd946ca1bc09506b9263dd634362';

  ApiClient() {

    _fikaroDio = _createFikaroDio();
  }


  // ============ Dio جدید (Fikaro) ============
  Dio _createFikaroDio() {
    final dio = Dio()
      ..options = BaseOptions(
        baseUrl: ApiConstant.baseUrlFikaro,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
         'Authorization': 'Bearer $_fikaroApiKey',
        },
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      )
      ..interceptors.addAll([
        if (kDebugMode) HttpFormatter(),
        InterceptorsWrapper(
          onRequest: (options, handler) {
            print('🚀 [Fikaro] درخواست: ${options.method} ${options.path}');
            if (options.data != null) {
              print('📦 [Fikaro] داده: ${options.data}');
            }
            return handler.next(options);
          },
          onResponse: (response, handler) {
            print('✅ [Fikaro] پاسخ: ${response.statusCode}');
            return handler.next(response);
          },
          onError: (error, handler) {
            print('❌ [Fikaro] خطا: ${error.message}');
            if (error.response != null) {
              print('📄 [Fikaro] پاسخ خطا: ${error.response?.data}');
            }
            return handler.next(error);
          },
        ),
      ]);

    return dio;
  }

  // ============ متد POST برای Fikaro ============
  Future<T> postFikaro<T>({
    required String endpoint,
    required Map<String, dynamic> data,
    required ResponseConverter<T> converter,
    bool newIsolate = true,
  }) async {
    return DataSourceUtil.dioCatchOrThrow(() async {
      Response response = await _fikaroDio.post(
        endpoint,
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

  // ============ متد GET برای Fikaro ============
  Future<T> getFikaro<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    required ResponseConverter<T> converter,
    bool newIsolate = true,
  }) async {
    return DataSourceUtil.dioCatchOrThrow(() async {
      Response response = await _fikaroDio.get(
        endpoint,
        queryParameters: queryParameters,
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

  // ============ متد PATCH برای Fikaro ============
  Future<T> patchFikaro<T>({
    required String endpoint,
    required Map<String, dynamic> data,
    required ResponseConverter<T> converter,
    bool newIsolate = true,
  }) async {
    return DataSourceUtil.dioCatchOrThrow(() async {
      Response response = await _fikaroDio.patch(
        endpoint,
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

  // ============ متد DELETE برای Fikaro ============
  Future<T> deleteFikaro<T>({
    required String endpoint,
    required ResponseConverter<T> converter,
    bool newIsolate = true,
  }) async {
    return DataSourceUtil.dioCatchOrThrow(() async {
      Response response = await _fikaroDio.delete(
        endpoint,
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