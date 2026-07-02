// lib/core/presentation/home/bloc/visit_event.dart
import 'package:equatable/equatable.dart';

abstract class VisitEvent extends Equatable {
  const VisitEvent();

  @override
  List<Object> get props => [];
}

class IncreaseVisitEvent extends VisitEvent {
  final String linkId;
  final String linkUrl;

  const IncreaseVisitEvent({
    required this.linkId,
    required this.linkUrl,
  });

  @override
  List<Object> get props => [linkId, linkUrl];
}