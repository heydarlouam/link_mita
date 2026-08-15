// lib/core/presentation/home/bloc/category_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import 'package:link_mita/core/data/models/category_model.dart';
import 'package:link_mita/core/data/repositories/category_repository.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_event.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_state.dart';
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import 'package:link_mita/core/data/models/category_model.dart';
import 'package:link_mita/core/data/repositories/category_repository.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_event.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_state.dart';

@injectable
class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryRepository _repository;

  CategoryBloc(this._repository) : super(const CategoryState()) {
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<SelectCategoryEvent>(_onSelectCategory);
    on<LoadMoreItemsEvent>(_onLoadMore);
    on<ChangeCategoryEvent>(_onChangeCategory);
    on<RefreshCategoriesEvent>(_onRefresh);
    on<OpenCategorySheetEvent>(_onOpenCategorySheet);
  }

  // ✅ باز شدن باتم‌شیت — state را کامل ریست می‌کند
  Future<void> _onOpenCategorySheet(
      OpenCategorySheetEvent event,
      Emitter<CategoryState> emit,
      ) async {
    if (event.profileId.isEmpty) {
      emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: 'شناسه پروفایل نامعتبر است',
      ));
      return;
    }

    // ریست کامل state
    emit(state.copyWith(
      status: CategoryStatus.loadingCategories,
      categoryItems: const [],
      clearSelectedCategoryId: true,
      clearSelectedCategoryName: true,
      selectedType: event.type,
      offset: 0,
      hasMore: true,
      clearErrorMessage: true,
    ));

    final result = await _repository.getCategories(event.profileId);

    await result.fold(
          (failure) async {
        emit(state.copyWith(
          status: CategoryStatus.error,
          errorMessage: failure.message,
        ));
      },
          (categories) async {
        final menuCategories = categories
            .where((c) => c.type == 'menu' || c.type == 'reserve')
            .toList();

        final portfolioCategories = categories
            .where((c) => c.type == 'portfolio')
            .toList();

        emit(state.copyWith(
          status: CategoryStatus.loaded,
          menuCategories: menuCategories,
          portfolioCategories: portfolioCategories,
          clearErrorMessage: true,
        ));

        // اولین دسته‌بندی همان type را انتخاب کن
        final list = event.type == 'menu'
            ? menuCategories
            : portfolioCategories;

        if (list.isEmpty) return;

        final firstId = list.first.$id;
        if (firstId == null || firstId.isEmpty) return;

        emit(state.copyWith(
          status: CategoryStatus.loadingFirstPage,
          selectedCategoryId: firstId,
          selectedType: event.type,
          categoryItems: const [],
          offset: 0,
          hasMore: true,
        ));

        await _fetchItems(firstId, emit, reset: true);
      },
    );
  }

  Future<void> _onLoadCategories(
      LoadCategoriesEvent event,
      Emitter<CategoryState> emit,
      ) async {
    if (event.profileId.isEmpty) {
      emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: 'شناسه پروفایل نامعتبر است',
      ));
      return;
    }

    emit(state.copyWith(status: CategoryStatus.loadingCategories));

    final result = await _repository.getCategories(event.profileId);

    result.fold(
          (failure) => emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: failure.message,
      )),
          (categories) {
        final menuCategories = categories
            .where((c) => c.type == 'menu' || c.type == 'reserve')
            .toList();

        final portfolioCategories = categories
            .where((c) => c.type == 'portfolio')
            .toList();

        emit(state.copyWith(
          status: CategoryStatus.loaded,
          menuCategories: menuCategories,
          portfolioCategories: portfolioCategories,
          clearErrorMessage: true,
        ));
      },
    );
  }

  Future<void> _onSelectCategory(
      SelectCategoryEvent event,
      Emitter<CategoryState> emit,
      ) async {
    emit(state.copyWith(
      status: CategoryStatus.loadingFirstPage,
      selectedCategoryId: event.categoryId,
      selectedType: event.type,
      categoryItems: const [],
      offset: 0,
      hasMore: true,
      clearErrorMessage: true,
    ));

    await _fetchItems(event.categoryId, emit, reset: true);
  }

  Future<void> _onLoadMore(
      LoadMoreItemsEvent event,
      Emitter<CategoryState> emit,
      ) async {
    if (state.status == CategoryStatus.loadingMore) return;
    if (!state.hasMore) return;
    if (state.status == CategoryStatus.loadingFirstPage) return;
    if (state.selectedCategoryId == null) return;
    if (state.categoryItems.isEmpty) return;

    emit(state.copyWith(status: CategoryStatus.loadingMore));

    await _fetchItems(state.selectedCategoryId!, emit);
  }

  Future<void> _onChangeCategory(
      ChangeCategoryEvent event,
      Emitter<CategoryState> emit,
      ) async {
    if (state.selectedType == null) return;

    add(SelectCategoryEvent(
      categoryId: event.categoryId,
      type: state.selectedType!,
    ));
  }

  Future<void> _onRefresh(
      RefreshCategoriesEvent event,
      Emitter<CategoryState> emit,
      ) async {
    if (state.selectedCategoryId != null && state.selectedType != null) {
      add(SelectCategoryEvent(
        categoryId: state.selectedCategoryId!,
        type: state.selectedType!,
      ));
    }
  }

  Future<void> _fetchItems(
      String categoryId,
      Emitter<CategoryState> emit, {
        bool reset = false,
      }) async {
    final result = await _repository.getCategoryItems(
      categoryId,
      offset: reset ? 0 : state.offset,
      limit: 10,
    );

    result.fold(
          (failure) => emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: failure.message,
      )),
          (items) {
        final updatedItems = reset
            ? items
            : [...state.categoryItems, ...items];

        final allCategories = [
          ...state.menuCategories,
          ...state.portfolioCategories,
        ];
        final selected = allCategories.where((cat) => cat.$id == categoryId);
        final selectedName = selected.isNotEmpty
            ? selected.first.name_fa ?? 'دسته‌بندی'
            : 'دسته‌بندی';

        emit(state.copyWith(
          status: CategoryStatus.loaded,
          categoryItems: updatedItems,
          offset: updatedItems.length,
          hasMore: items.length == 10,
          selectedCategoryName: selectedName,
          clearErrorMessage: true,
        ));
      },
    );
  }
}
// @injectable
// class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
//   final CategoryRepository _repository;
//
//   CategoryBloc(this._repository) : super(const CategoryState()) {
//     on<LoadCategoriesEvent>(_onLoadCategories);
//     on<SelectCategoryEvent>(_onSelectCategory);
//     on<LoadMoreItemsEvent>(_onLoadMore);
//     on<ChangeCategoryEvent>(_onChangeCategory);
//     on<RefreshCategoriesEvent>(_onRefresh);
//   }
//
//   Future<void> _onLoadCategories(
//       LoadCategoriesEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (event.profileId.isEmpty) {
//       emit(state.copyWith(status: CategoryStatus.error, errorMessage: 'شناسه پروفایل نامعتبر است'));
//       return;
//     }
//
//     emit(state.copyWith(status: CategoryStatus.loadingCategories));
//
//     final result = await _repository.getCategories(event.profileId);
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         status: CategoryStatus.error,
//         errorMessage: failure.message,
//       )),
//           (categories) {
//         // final menuCategories = categories.where((c) => c.type == 'menu').toList();
//         // final portfolioCategories = categories.where((c) => c.type == 'portfolio').toList();
//             final menuCategories = categories.where((c) =>
//             c.type == 'menu' || c.type == 'reserve'
//             ).toList();
//
//             final portfolioCategories = categories.where((c) =>
//             c.type == 'portfolio'
//             ).toList();
//
//         emit(state.copyWith(
//           status: CategoryStatus.loaded,
//           menuCategories: menuCategories,
//           portfolioCategories: portfolioCategories,
//           errorMessage: null,
//         ));
//       },
//     );
//   }
//
//   Future<void> _onSelectCategory(
//       SelectCategoryEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     emit(state.copyWith(
//       status: CategoryStatus.loadingFirstPage,
//       selectedCategoryId: event.categoryId,
//       selectedType: event.type,
//       categoryItems: [],
//       offset: 0,
//       hasMore: true,
//       errorMessage: null,
//     ));
//
//     await _fetchItems(event.categoryId, emit, reset: true);
//   }
//
//   Future<void> _onLoadMore(
//       LoadMoreItemsEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.status == CategoryStatus.loadingMore) return;
//     if (!state.hasMore) return;
//     if (state.status == CategoryStatus.loadingFirstPage) return;
//     if (state.selectedCategoryId == null) return;
//     if (state.categoryItems.isEmpty) return;
//
//     emit(state.copyWith(status: CategoryStatus.loadingMore));
//
//     await _fetchItems(state.selectedCategoryId!, emit);
//   }
//
//   Future<void> _onChangeCategory(
//       ChangeCategoryEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.selectedType == null) return;
//
//     add(SelectCategoryEvent(
//       categoryId: event.categoryId,
//       type: state.selectedType!,
//     ));
//   }
//
//   Future<void> _onRefresh(
//       RefreshCategoriesEvent event,
//       Emitter<CategoryState> emit,
//       ) async {
//     if (state.selectedCategoryId != null && state.selectedType != null) {
//       add(SelectCategoryEvent(
//         categoryId: state.selectedCategoryId!,
//         type: state.selectedType!,
//       ));
//     }
//   }
//
//   Future<void> _fetchItems(
//       String categoryId,
//       Emitter<CategoryState> emit, {
//         bool reset = false,
//       }) async {
//     final result = await _repository.getCategoryItems(
//       categoryId,
//       offset: reset ? 0 : state.offset,
//       limit: 10,
//     );
//
//     result.fold(
//           (failure) => emit(state.copyWith(
//         status: CategoryStatus.error,
//         errorMessage: failure.message,
//       )),
//           (items) {
//         final updatedItems = reset
//             ? items
//             : [...state.categoryItems, ...items];
//
//         // پیدا کردن نام دسته‌بندی
//         final allCategories = [...state.menuCategories, ...state.portfolioCategories];
//         final selected = allCategories.where((cat) => cat.$id == categoryId);
//         final selectedName = selected.isNotEmpty
//             ? selected.first.name_fa ?? 'دسته‌بندی'
//             : 'دسته‌بندی';
//
//         emit(state.copyWith(
//           status: CategoryStatus.loaded,
//           categoryItems: updatedItems,
//           offset: updatedItems.length,
//           hasMore: items.length == 10,
//           selectedCategoryName: selectedName,
//           errorMessage: null,
//         ));
//       },
//     );
//   }
// }