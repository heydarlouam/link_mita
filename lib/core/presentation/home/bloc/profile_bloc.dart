import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:link_mita/core/data/repositories/domain_repository.dart';

import 'profile_event.dart';
import 'profile_state.dart';

// @injectable
// class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
//   final ProfileRepository _repository;
//
//   ProfileBloc(this._repository) : super(ProfileInitial()) {
//     on<GetProfileEvent>((event, emit) async {
//       emit(GetProfileLoading());
//
//       final result = await _repository.getProfile(event.domain);
//       result.fold(
//             (failure) => emit(GetProfileError(failure.message)),
//             (data) => emit(GetProfileLoaded(data)),
//       );
//     });
//   }
// }
// profile_bloc.dart

// @injectable
// class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
//   final ProfileRepository _repository;
//
//   ProfileBloc(this._repository) : super(ProfileInitial()) {
//     on<GetProfileEvent>((event, emit) async {
//       emit(GetProfileLoading());
//
//       // اگر username وجود داشت، از اون استفاده کن
//       // وگرنه از domain استفاده کن
//       final result = await _repository.getProfile(
//         event.domain,
//         username: event.username, // ← اضافه کن
//       );
//
//       result.fold(
//             (failure) => emit(GetProfileError(failure.message)),
//             (data) => emit(GetProfileLoaded(data)),
//       );
//     });
//   }
// }
// profile_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'profile_event.dart';
import 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final DomainRepository _domainRepository;

  ProfileBloc(this._domainRepository) : super(ProfileInitial()) {
    on<GetProfileEvent>((event, emit) async {
      emit(GetProfileLoading());

      // اگر path وجود داشت، از sendPathRequest استفاده کن
      // در غیر این صورت از sendDomainRequest استفاده کن
      // final result = event.path != null && event.path!.isNotEmpty
      //     ? await _domainRepository.sendPathRequest(event.path!)
      //     : await _domainRepository.sendDomainRequest(event.domain!);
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