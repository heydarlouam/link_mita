// lib/core/di/core_injection.dart
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/datasource/services/api_client.dart';

@module
abstract class CoreInjectionModule {
  @lazySingleton
  ApiClient get apiClient => ApiClient();

// ⚠️ AppwriteService حذف شد - دیگر نیازی نیست
}