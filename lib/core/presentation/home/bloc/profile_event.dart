
import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class GetProfileEvent extends ProfileEvent {
  final String? domain;  // برای حالت domain
  final String? path;    // برای حالت path

  const GetProfileEvent({
    this.domain,
    this.path,
  });

  @override
  List<Object> get props => [domain ?? '', path ?? ''];
}