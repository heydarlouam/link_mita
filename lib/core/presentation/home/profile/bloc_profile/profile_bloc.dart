import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/repositories/domain_repository.dart';

import 'profile_event.dart';
import 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final DomainRepository _domainRepository;

  ProfileBloc(this._domainRepository) : super(ProfileInitial()) {
    on<GetProfileEvent>((event, emit) async {
      emit(GetProfileLoading());

      final hasPath =
          event.path != null &&
              event.path!.trim().isNotEmpty;

      final result = hasPath
          ? await _domainRepository.sendPathRequest(
        event.path!.trim(),
      )
          : await _domainRepository.sendDomainRequest(
        event.domain!.trim(),
      );

      result.fold(
            (failure) => emit(GetProfileError(failure.message)),
            (data) => emit(GetProfileLoaded(data)),
      );
    });
  }
}