// lib/core/presentation/home/bloc/visit_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/data/repositories/visit_repository.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_event.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_state.dart';



@injectable
class VisitBloc extends Bloc<VisitEvent, VisitState> {
  final VisitRepository _visitRepository;

  VisitBloc(this._visitRepository) : super(VisitInitial()) {
    on<IncreaseVisitEvent>((event, emit) async {
      // فقط یک بار State رو به Loading می‌بریم (اختیاری)
      // ولی کاربر چیزی نمی‌بینه

      // اول لینک رو باز می‌کنیم
      await LaunchUtil.launchWeb(event.linkUrl, event.linkId);

      // سپس بازدید رو افزایش می‌دیم (بیصدا در پس‌زمینه)
      // نتیجه رو نادیده می‌گیریم و هیچ Stateای ارسال نمی‌کنیم
      await _visitRepository.increaseVisit(event.linkId);

      // هیچ Stateای ارسال نمی‌شه → کاربر هیچ چیزی نمی‌بینه
    });
  }
}