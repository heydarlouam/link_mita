// lib/core/data/network/api_constant.dart
class ApiConstant {
  // ============ Base URL ============
  static const String baseUrlFikaro = 'https://api.fikaro.ir/tmlinks/v1';

  // ============ Endpoints قدیمی (TM) ============
  static const String executions = 'executions';

  // ============ Endpoints جدید (Fikaro) ============
  static const String fnGetProfile = '/fn/getprofil';
  static const String profileCategories = '/profile_categories';
  static const String categoryItems = '/category_items';
  static const String profileLinks = '/profile_links';
  static const String appointments = '/appointments';
  static const String workingHours = '/working_hours';
  static const String visitLink = '/fn/visitpl';
  static const String fnValidateAppointment = '/fn/validate_appointment';
}