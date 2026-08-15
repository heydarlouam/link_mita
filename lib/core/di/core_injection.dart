import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/network/api_client.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/time_slot_service.dart';




@module
abstract class CoreInjectionModule {
  @lazySingleton
  ApiClient get apiClient => ApiClient();
}
