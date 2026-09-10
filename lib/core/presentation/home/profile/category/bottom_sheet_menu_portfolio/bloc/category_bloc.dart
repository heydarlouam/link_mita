// lib/core/presentation/home/bloc/category_bloc.dart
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

  // ✅ ذخیره profileId جاری
  String? _currentProfileId;

  // ✅ لیست دسته‌بندی‌های معتبر برای کاربر جاری
  List<String> _validCategoryIds = [];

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

    // ✅ ذخیره profileId جاری
    _currentProfileId = event.profileId;
    _validCategoryIds = [];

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

    print("🔵 OpenCategorySheet - profileId: ${event.profileId}, type: ${event.type}");

    final result = await _repository.getCategories(event.profileId);

    await result.fold(
          (failure) async {
        emit(state.copyWith(
          status: CategoryStatus.error,
          errorMessage: failure.message,
        ));
      },
          (categories) async {
        // ✅ فیلتر کردن دسته‌بندی‌هایی که به کاربر جاری تعلق دارند
        final filteredCategories = categories
            .where((c) => c.profileId == event.profileId)
            .toList();

        // ✅ ذخیره IDs دسته‌بندی‌های معتبر
        _validCategoryIds = filteredCategories
            .where((c) => c.id != null && c.id!.isNotEmpty)
            .map((c) => c.id!)
            .toList();

        print('✅ Total categories from API: ${categories.length}');
        print('✅ Filtered categories (by profileId): ${filteredCategories.length}');
        print('✅ Valid category IDs: $_validCategoryIds');

        final menuCategories = filteredCategories
            .where((c) => c.type == 'menu' || c.type == 'reserve')
            .toList();

        final portfolioCategories = filteredCategories
            .where((c) => c.type == 'portfolio')
            .toList();

        emit(state.copyWith(
          status: CategoryStatus.loaded,
          menuCategories: menuCategories,
          portfolioCategories: portfolioCategories,
          clearErrorMessage: true,
        ));

        // انتخاب اولین دسته‌بندی
        final list = event.type == 'menu' ? menuCategories : portfolioCategories;

        if (list.isEmpty) {
          print('⚠️ No categories found for profileId: ${event.profileId}');
          return;
        }

        final firstId = list.first.id;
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

    // ✅ ذخیره profileId جاری
    _currentProfileId = event.profileId;
    _validCategoryIds = [];

    emit(state.copyWith(status: CategoryStatus.loadingCategories));

    final result = await _repository.getCategories(event.profileId);

    result.fold(
          (failure) => emit(state.copyWith(
        status: CategoryStatus.error,
        errorMessage: failure.message,
      )),
          (categories) {
        // ✅ فیلتر کردن دسته‌بندی‌هایی که به کاربر جاری تعلق دارند
        final filteredCategories = categories
            .where((c) => c.profileId == event.profileId)
            .toList();

        // ✅ ذخیره IDs دسته‌بندی‌های معتبر
        _validCategoryIds = filteredCategories
            .where((c) => c.id != null && c.id!.isNotEmpty)
            .map((c) => c.id!)
            .toList();

        print('✅ Total categories from API: ${categories.length}');
        print('✅ Filtered categories (by profileId): ${filteredCategories.length}');

        final menuCategories = filteredCategories
            .where((c) => c.type == 'menu' || c.type == 'reserve')
            .toList();

        final portfolioCategories = filteredCategories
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
    // ✅ اگر categoryId معتبر نیست، هیچ کاری نکن
    if (!_validCategoryIds.contains(event.categoryId)) {
      print('⚠️ CategoryId ${event.categoryId} is not valid for current user');
      emit(state.copyWith(
        status: CategoryStatus.loaded,
        categoryItems: const [],
        hasMore: false,
        errorMessage: 'دسته‌بندی نامعتبر است',
      ));
      return;
    }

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

    // ✅ اگر categoryId معتبر نیست، هیچ کاری نکن
    if (!_validCategoryIds.contains(state.selectedCategoryId)) {
      print('⚠️ CategoryId ${state.selectedCategoryId} is not valid');
      return;
    }

    emit(state.copyWith(status: CategoryStatus.loadingMore));

    await _fetchItems(state.selectedCategoryId!, emit);
  }

  Future<void> _onChangeCategory(
      ChangeCategoryEvent event,
      Emitter<CategoryState> emit,
      ) async {
    // ✅ اگر categoryId معتبر نیست، هیچ کاری نکن
    if (!_validCategoryIds.contains(event.categoryId)) {
      print('⚠️ CategoryId ${event.categoryId} is not valid for current user');
      return;
    }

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
    if (_currentProfileId == null || _currentProfileId!.isEmpty) {
      print('⚠️ _currentProfileId is null or empty');
      return;
    }

    // ✅ اصلاح: استفاده از پارامتر موقعیتی (بدون نام)
    add(LoadCategoriesEvent(_currentProfileId!));
  }

  Future<void> _fetchItems(
      String categoryId,
      Emitter<CategoryState> emit, {
        bool reset = false,
      }) async {
    // ✅ اگر categoryId معتبر نیست، هیچ کاری نکن
    if (!_validCategoryIds.contains(categoryId)) {
      print('⚠️ CategoryId $categoryId is not valid for current user');
      emit(state.copyWith(
        status: CategoryStatus.loaded,
        categoryItems: const [],
        hasMore: false,
        errorMessage: 'دسته‌بندی نامعتبر است',
      ));
      return;
    }

    print('🔵 _fetchItems - categoryId: $categoryId, reset: $reset, offset: ${reset ? 0 : state.offset}');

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
        // ✅ فیلتر کردن آیتم‌هایی که profile_categories_id معتبر دارند
        final filteredItems = items
            .where((item) =>
        item.profileCategoryId != null &&
            item.profileCategoryId!.isNotEmpty &&
            _validCategoryIds.contains(item.profileCategoryId))
            .toList();

        print('✅ Total items from API: ${items.length}');
        print('✅ Valid items (by profile_categories_id): ${filteredItems.length}');

        final updatedItems = reset
            ? filteredItems
            : [...state.categoryItems, ...filteredItems];

        final allCategories = [...state.menuCategories, ...state.portfolioCategories];
        final selected = allCategories.where((cat) => cat.id == categoryId);
        final selectedName = selected.isNotEmpty
            ? selected.first.nameFa ?? 'دسته‌بندی'
            : 'دسته‌بندی';

        emit(state.copyWith(
          status: CategoryStatus.loaded,
          categoryItems: updatedItems,
          offset: updatedItems.length,
          hasMore: items.length == 10,
          selectedCategoryName: selectedName,
          clearErrorMessage: true,
        ));

        print('✅ State updated with ${updatedItems.length} items');
      },
    );
  }
}