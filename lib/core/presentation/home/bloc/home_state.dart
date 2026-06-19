


import 'package:equatable/equatable.dart';
import 'package:link_mita/core/data/models/home_response_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

class GetHomeLoading extends HomeState {}

class GetHomeError extends HomeState {
  final String message;
  const GetHomeError(this.message);

  @override
  List<Object> get props => [message];
}

class GetHomeLoaded extends HomeState {
  final HomeResponseModel data;
  const GetHomeLoaded(this.data);

  @override
  List<Object> get props => [data];
}