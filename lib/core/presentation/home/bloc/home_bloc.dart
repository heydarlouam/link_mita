import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/repositories/home_repository.dart';
import 'package:link_mita/core/presentation/home/bloc/home_event.dart';
import 'package:link_mita/core/presentation/home/bloc/home_state.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc(this._repository) : super(HomeInitial()) {
    on<GetHomeDataEvent>((event, emit) async {
      emit(GetHomeLoading());

      final result = await _repository.getData();
      result.fold(
            (failure) => emit(GetHomeError(failure.message)),
            (data) => emit(GetHomeLoaded(data)),
      );
    });
  }
}