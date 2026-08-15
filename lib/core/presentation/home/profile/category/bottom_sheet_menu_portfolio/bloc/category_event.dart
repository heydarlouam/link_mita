// lib/core/presentation/home/bloc/category_event.dart


import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoriesEvent extends CategoryEvent {
  final String profileId;

  const LoadCategoriesEvent(this.profileId);

  @override
  List<Object?> get props => [profileId];
}

class SelectCategoryEvent extends CategoryEvent {
  final String categoryId;
  final String type;

  const SelectCategoryEvent({
    required this.categoryId,
    required this.type,
  });

  @override
  List<Object?> get props => [categoryId, type];
}

class LoadMoreItemsEvent extends CategoryEvent {}

class ChangeCategoryEvent extends CategoryEvent {
  final String categoryId;

  const ChangeCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class RefreshCategoriesEvent extends CategoryEvent {}

class OpenCategorySheetEvent extends CategoryEvent {
  final String profileId;
  final String type; // 'menu' یا 'portfolio'

  const OpenCategorySheetEvent({
    required this.profileId,
    required this.type,
  });

  @override
  List<Object?> get props => [profileId, type];
}
// abstract class CategoryEvent extends Equatable {
//   const CategoryEvent();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadCategoriesEvent extends CategoryEvent {
//   final String profileId;
//
//   const LoadCategoriesEvent(this.profileId);
//
//   @override
//   List<Object?> get props => [profileId];
// }
//
// class SelectCategoryEvent extends CategoryEvent {
//   final String categoryId;
//   final String type;
//
//   const SelectCategoryEvent({
//     required this.categoryId,
//     required this.type,
//   });
//
//   @override
//   List<Object?> get props => [categoryId, type];
// }
//
// class LoadMoreItemsEvent extends CategoryEvent {}
//
// class ChangeCategoryEvent extends CategoryEvent {
//   final String categoryId;
//
//   const ChangeCategoryEvent(this.categoryId);
//
//   @override
//   List<Object?> get props => [categoryId];
// }
//
// class RefreshCategoriesEvent extends CategoryEvent {}