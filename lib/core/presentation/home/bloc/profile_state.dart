// profile_state.dart
import 'package:equatable/equatable.dart';
import 'package:link_mita/core/data/models/domain_response_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class GetProfileLoading extends ProfileState {}

class GetProfileError extends ProfileState {
  final String message;

  const GetProfileError(this.message);

  @override
  List<Object> get props => [message];
}

class GetProfileLoaded extends ProfileState {
  final DomainResponseModel data;  // ← از DomainResponseModel استفاده کن

  const GetProfileLoaded(this.data);

  @override
  List<Object> get props => [data];
}