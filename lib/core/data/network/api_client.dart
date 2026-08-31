import 'package:dio/dio.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:link_mita/core/data/util/data_source_util.dart';
import 'package:link_mita/core/data/util/isolate_parser.dart';

import 'package:dio/dio.dart';
import 'package:dio_http_formatter/dio_http_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:link_mita/core/data/util/data_source_util.dart';
import 'package:link_mita/core/data/util/isolate_parser.dart';

typedef ResponseConverter<T> = T Function(dynamic response);

class ApiClient {
  late Dio _tmDio; // Dio برای TM API (قدیمی)
  late Dio _fikaroDio; // Dio جدید برای Fikaro API

  ApiClient() {
    _tmDio = _createTMDio();
    _fikaroDio = _createFikaroDio(); // Dio جدید برای Fikaro
  }

  // ============ Dio قدیمی (TM) ============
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

  // ============ Dio جدید (Fikaro) ============
  Dio _createFikaroDio() {
    const baseUrl = 'https://api.fikaro.ir/tmlinks/v1';

    final dio = Dio()
      ..options = BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      )
      ..interceptors.addAll([
        if (kDebugMode) HttpFormatter(),
        // Interceptor برای لاگ کردن
        InterceptorsWrapper(
          onRequest: (options, handler) {
            print('🚀 [Fikaro] درخواست: ${options.method} ${options.path}');
            print('📦 [Fikaro] داده: ${options.data}');
            return handler.next(options);
          },
          onResponse: (response, handler) {
            print('✅ [Fikaro] پاسخ: ${response.statusCode}');
            return handler.next(response);
          },
          onError: (error, handler) {
            print('❌ [Fikaro] خطا: ${error.message}');
            return handler.next(error);
          },
        ),
      ]);

    return dio;
  }

  // ============ متد قدیمی (TM) ============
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

  // ============ متد جدید (Fikaro) ============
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

  // ============ متد GET برای Fikaro (در صورت نیاز) ============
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
}
//
// typedef ResponseConverter<T> = T Function(dynamic response);
//
// class ApiClient {
//
//   late Dio _tmDio; // Dio جدید برای TM API
//
//   ApiClient() {
//
//     _tmDio = _createTMDio(); // Dio مخصوص TM
//   }
//
//
//
//
//
//
//   Dio _createTMDio() {
//     const baseUrl = 'https://api.p.tmapp.ir/executions';
//
//     final dio = Dio()
//       ..options = BaseOptions(
//         baseUrl: baseUrl,
//         headers: {
//           'Content-Type': 'application/json',
//           'X-Appwrite-Project': '6a33c3ab002a69762b8d',
//         },
//       )
//       ..interceptors.addAll([
//         if (kDebugMode) HttpFormatter(),
//       ]);
//
//     return dio;
//   }
//
//   Future<T> postTM<T>(
//       String url, {
//         required Map<String, dynamic> data,
//         required ResponseConverter<T> converter,
//         bool newIsolate = true,
//       }) async {
//     return DataSourceUtil.dioCatchOrThrow(() async {
//       Response response = await _tmDio.post(
//         url,
//         data: data,
//       );
//
//       final useIsolate = !kIsWeb && newIsolate;
//
//       if (!useIsolate) {
//         return converter(response.data);
//       }
//
//       final isolateParse = IsolateParser<T>(
//         response.data as Map<String, dynamic>,
//         converter,
//       );
//       return await isolateParse.parseInBackground();
//     });
//   }
//
//
//
//
// }