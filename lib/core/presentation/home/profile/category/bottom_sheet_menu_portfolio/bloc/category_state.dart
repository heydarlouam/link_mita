// lib/core/presentation/home/bloc/category_state.dart


import 'package:equatable/equatable.dart';
import 'package:link_mita/core/data/models/category_model.dart';

import 'package:equatable/equatable.dart';
import 'package:link_mita/core/data/models/category_model.dart';

enum CategoryStatus {
  initial,
  loadingCategories,
  loadingFirstPage,
  loadingMore,
  loaded,
  error,
}

class CategoryState extends Equatable {
  final CategoryStatus status;
  final List<CategoryModel> menuCategories;
  final List<CategoryModel> portfolioCategories;
  final List<CategoryItemModel> categoryItems;
  final String? selectedCategoryId;
  final String? selectedCategoryName;
  final String? selectedType;
  final int offset;
  final bool hasMore;
  final String? errorMessage;

  const CategoryState({
    this.status = CategoryStatus.initial,
    this.menuCategories = const [],
    this.portfolioCategories = const [],
    this.categoryItems = const [],
    this.selectedCategoryId,
    this.selectedCategoryName,
    this.selectedType,
    this.offset = 0,
    this.hasMore = true,
    this.errorMessage,
  });

  CategoryState copyWith({
    CategoryStatus? status,
    List<CategoryModel>? menuCategories,
    List<CategoryModel>? portfolioCategories,
    List<CategoryItemModel>? categoryItems,
    String? selectedCategoryId,
    bool clearSelectedCategoryId = false,
    String? selectedCategoryName,
    bool clearSelectedCategoryName = false,
    String? selectedType,
    bool clearSelectedType = false,
    int? offset,
    bool? hasMore,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CategoryState(
      status: status ?? this.status,
      menuCategories: menuCategories ?? this.menuCategories,
      portfolioCategories: portfolioCategories ?? this.portfolioCategories,
      categoryItems: categoryItems ?? this.categoryItems,
      selectedCategoryId: clearSelectedCategoryId
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      selectedCategoryName: clearSelectedCategoryName
          ? null
          : (selectedCategoryName ?? this.selectedCategoryName),
      selectedType: clearSelectedType
          ? null
          : (selectedType ?? this.selectedType),
      offset: offset ?? this.offset,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    menuCategories,
    portfolioCategories,
    categoryItems,
    selectedCategoryId,
    selectedCategoryName,
    selectedType,
    offset,
    hasMore,
    errorMessage,
  ];
}

//
// enum CategoryStatus {
//   initial,
//   loadingCategories,
//   loadingFirstPage,
//   loadingMore,
//   loaded,
//   error,
// }
//
// class CategoryState extends Equatable {
//   final CategoryStatus status;
//   final List<CategoryModel> menuCategories;
//   final List<CategoryModel> portfolioCategories;
//   final List<CategoryItemModel> categoryItems;
//   final String? selectedCategoryId;
//   final String? selectedCategoryName;
//   final String? selectedType;
//   final int offset;
//   final bool hasMore;
//   final String? errorMessage;
//
//   const CategoryState({
//     this.status = CategoryStatus.initial,
//     this.menuCategories = const [],
//     this.portfolioCategories = const [],
//     this.categoryItems = const [],
//     this.selectedCategoryId,
//     this.selectedCategoryName,
//     this.selectedType,
//     this.offset = 0,
//     this.hasMore = true,
//     this.errorMessage,
//   });
//
//   CategoryState copyWith({
//     CategoryStatus? status,
//     List<CategoryModel>? menuCategories,
//     List<CategoryModel>? portfolioCategories,
//     List<CategoryItemModel>? categoryItems,
//     String? selectedCategoryId,
//     String? selectedCategoryName,
//     String? selectedType,
//     int? offset,
//     bool? hasMore,
//     String? errorMessage,
//   }) {
//     return CategoryState(
//       status: status ?? this.status,
//       menuCategories: menuCategories ?? this.menuCategories,
//       portfolioCategories: portfolioCategories ?? this.portfolioCategories,
//       categoryItems: categoryItems ?? this.categoryItems,
//       selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
//       selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
//       selectedType: selectedType ?? this.selectedType,
//       offset: offset ?? this.offset,
//       hasMore: hasMore ?? this.hasMore,
//       errorMessage: errorMessage ?? this.errorMessage,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     status,
//     menuCategories,
//     portfolioCategories,
//     categoryItems,
//     selectedCategoryId,
//     selectedCategoryName,
//     selectedType,
//     offset,
//     hasMore,
//     errorMessage,
//   ];
// }