// lib/core/presentation/home/bloc/visit_state.dart
import 'package:equatable/equatable.dart';

abstract class VisitState extends Equatable {
  const VisitState();

  @override
  List<Object> get props => [];
}

class VisitInitial extends VisitState {}

// این Stateها رو دیگه استفاده نمی‌کنیم ولی برای ساختار بلوک لازم هستن
class VisitLoading extends VisitState {}

class VisitSuccess extends VisitState {}

class VisitError extends VisitState {
  final String message;
  const VisitError(this.message);
  @override
  List<Object> get props => [message];
}