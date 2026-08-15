// lib/core/presentation/home/widget/category_bottom_sheet.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/entypo_icons.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:intl/intl.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/data/models/category_model.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_event.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_state.dart';

enum ItemsViewMode { mixed, list, grid }


class _MixedRow {
  final bool isText;
  final List<CategoryItemModel> items;

  _MixedRow.text(CategoryItemModel item)
      : isText = true,
        items = [item];

  _MixedRow.images(List<CategoryItemModel> imgs)
      : isText = false,
        items = imgs;
}


class CategoryBottomSheet extends StatefulWidget {
  final String profileId;
  final String type; // 'menu' یا 'portfolio'

  const CategoryBottomSheet({
    super.key,
    required this.profileId,
    required this.type,
  });

  @override
  State<CategoryBottomSheet> createState() => _CategoryBottomSheetState();

  static Future<void> show(
      BuildContext context, {
        required String profileId,
        required String type,
      }) {
    final bloc = context.read<CategoryBloc>();

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return BlocProvider.value(
          value: bloc,
          child: CategoryBottomSheet(
            profileId: profileId,
            type: type,
          ),
        );
      },
    );
  }
}

class _CategoryBottomSheetState extends State<CategoryBottomSheet> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
// داخل State:
  ItemsViewMode _viewMode = ItemsViewMode.mixed; // دیفالت ترکیبی


  // ✅ متد کمکی برای بررسی null یا خالی بودن
  // bool _isValid(String? value) {
  //   return value != null && value.isNotEmpty && value != 'NULL';
  // }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoryBloc>().add(
        OpenCategorySheetEvent(
          profileId: widget.profileId,
          type: widget.type,
        ),
      );
    });
  }
  // @override
  // void initState() {
  //   super.initState();
  //   _scrollController.addListener(_onScroll);
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (mounted) {
  //       context.read<CategoryBloc>().add(LoadCategoriesEvent(widget.profileId));
  //     }
  //   });
  // }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore) return;
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<CategoryBloc>().state;
      if (state.hasMore && state.status != CategoryStatus.loadingMore) {
        _isLoadingMore = true;
        context.read<CategoryBloc>().add(LoadMoreItemsEvent());
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocConsumer<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state.status == CategoryStatus.error && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final categories = widget.type == 'menu'
            ? state.menuCategories
            : state.portfolioCategories;

        final title = widget.type == 'menu' ? 'منوها' : 'نمونه کارها';

        if (state.status == CategoryStatus.loadingCategories) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.5,
            decoration: BoxDecoration(
              color: colorScheme.background,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator.adaptive(),
                  const SizedBox(height: 16),
                  Text(
                    'در حال بارگذاری دسته‌بندی‌ها...',
                    style: TextStyle(color: colorScheme.onBackground),
                  ),
                ],
              ),
            ),
          );
        }

        if (categories.isEmpty) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.3,
            decoration: BoxDecoration(
              color: colorScheme.background,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Center(
              child: Text(
                'هیچ دسته‌بندی وجود ندارد',
                style: TextStyle(color: colorScheme.onBackground),
              ),
            ),
          );
        }


        // if (state.selectedCategoryId == null && categories.isNotEmpty) {
        //   WidgetsBinding.instance.addPostFrameCallback((_) {
        //     if (mounted) {
        //       context.read<CategoryBloc>().add(SelectCategoryEvent(
        //         categoryId: categories.first.$id!,
        //         type: widget.type,
        //       ));
        //     }
        //   });
        // }

        String? selectedId = state.selectedCategoryId;
        if (selectedId != null &&
            !categories.any((cat) => cat.$id == selectedId)) {
          selectedId = categories.first.$id;
        }

        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: colorScheme.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              _buildHeader(context, title, categories.length),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withOpacity(0.3),
              ),
              _buildCategoryTabs(context, categories, selectedId),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withOpacity(0.3),
              ),
              // ✅ دکمه تغییر حالت نمایش
              _buildViewToggle(context),
              Divider(
                height: 1,
                color: colorScheme.outlineVariant.withOpacity(0.3),
              ),
              _buildItemsList(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, String title, int count) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onBackground,
                  ),
                ),
                Text(
                  '$count دسته‌بندی',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'بستن',
              style: TextStyle(
                color: colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(
      BuildContext context,
      List<CategoryModel> categories,
      String? selectedId,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedId == category.$id;

          // ✅ فقط نام دسته‌بندی رو بررسی می‌کنیم، اگر نباشه نمایش نمیده
          final hasName = _isValid(category.name_fa);
          if (!hasName) return const SizedBox.shrink();

          return GestureDetector(
            onTap: () {
              if (selectedId != category.$id) {
                context.read<CategoryBloc>().add(
                  ChangeCategoryEvent(category.$id!),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? colorScheme.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  category.name_fa!,
                  style: TextStyle(
                    color: isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ دکمه تغییر حالت نمایش
  // Widget _buildViewToggle(BuildContext context) {
  //   final colorScheme = Theme.of(context).colorScheme;
  //
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.end,
  //       children: [
  //         Container(
  //           decoration: BoxDecoration(
  //             color: colorScheme.surfaceVariant.withOpacity(0.5),
  //             borderRadius: BorderRadius.circular(8),
  //           ),
  //           child: Row(
  //             children: [
  //               // ✅ دکمه حالت لیست
  //               _buildToggleButton(
  //                 context: context,
  //                 icon: Typicons.th_list,
  //                 isSelected: _isListView,
  //                 onTap: () {
  //                   setState(() {
  //                     _isListView = true;
  //                   });
  //                 },
  //               ),
  //               // ✅ دکمه حالت گرید
  //               _buildToggleButton(
  //                 context: context,
  //                 icon: Typicons.th,
  //                 isSelected: !_isListView,
  //                 onTap: () {
  //                   setState(() {
  //                     _isListView = false;
  //                   });
  //                 },
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildViewToggle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _buildToggleButton(
                  context: context,
                  icon: Typicons.th_large, // ترکیبی
                  isSelected: _viewMode == ItemsViewMode.mixed,
                  onTap: () => setState(() => _viewMode = ItemsViewMode.mixed),
                ),
                _buildToggleButton(
                  context: context,
                  icon: Typicons.th_list,
                  isSelected: _viewMode == ItemsViewMode.list,
                  onTap: () => setState(() => _viewMode = ItemsViewMode.list),
                ),
                _buildToggleButton(
                  context: context,
                  icon: Typicons.th,
                  isSelected: _viewMode == ItemsViewMode.grid,
                  onTap: () => setState(() => _viewMode = ItemsViewMode.grid),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  bool _isValid(String? value) {
    if (value == null) return false;
    final v = value.trim();
    if (v.isEmpty) return false;
    final u = v.toUpperCase();
    if (u == 'NULL' || u == 'UNDEFINED') return false;
    return true;
  }

  bool _hasPrice(CategoryItemModel item) {
    if (!_isValid(item.price)) return false;
    final digits = item.price!.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isNotEmpty && digits != '0';
  }

  bool _isImageOnly(CategoryItemModel item) {
    final hasImage = _isValid(item.image_url);
    final hasText =
        _isValid(item.title) || _isValid(item.description) || _hasPrice(item);
    return hasImage && !hasText;
  }
  Widget _buildToggleButton({
    required BuildContext context,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
        ),
      ),
    );
  }
  Widget _buildItemsList(BuildContext context, CategoryState state) {
    final colorScheme = Theme.of(context).colorScheme;

    if (state.status == CategoryStatus.loadingFirstPage) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator.adaptive(),
              const SizedBox(height: 16),
              Text(
                'در حال بارگذاری آیتم‌ها...',
                style: TextStyle(color: colorScheme.onBackground),
              ),
            ],
          ),
        ),
      );
    }

    if (state.categoryItems.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Entypo.inbox, size: 60, color: colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                'هیچ آیتمی در این دسته‌بندی وجود ندارد',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    switch (_viewMode) {
      case ItemsViewMode.mixed:
        return _buildMixedList(context, state);
      case ItemsViewMode.list:
        return _buildPureList(context, state);
      case ItemsViewMode.grid:
        return _buildPureGrid(context, state);
    }
  }
  /// ترتیب API حفظ می‌شود.
  /// متن → ردیف لیست
  /// عکس‌های متوالی → جفت‌جفت (باقیمانده ۱ تا = تمام‌عرض)
  List<_MixedRow> _buildMixedRows(List<CategoryItemModel> items) {
    final rows = <_MixedRow>[];
    final pendingImages = <CategoryItemModel>[];

    void flushImages() {
      for (var i = 0; i < pendingImages.length; i += 2) {
        final end =
        (i + 2 <= pendingImages.length) ? i + 2 : pendingImages.length;
        rows.add(_MixedRow.images(pendingImages.sublist(i, end)));
      }
      pendingImages.clear();
    }

    for (final item in items) {
      if (_isImageOnly(item)) {
        pendingImages.add(item);
      } else {
        flushImages();
        rows.add(_MixedRow.text(item));
      }
    }
    flushImages();

    return rows;
  }
// ----- ترکیبی (پیش‌فرض) -----
  Widget _buildMixedList(BuildContext context, CategoryState state) {
    final rows = _buildMixedRows(state.categoryItems);
    final showLoader = state.hasMore;

    return Expanded(
      child: ListView.builder(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: rows.length + (showLoader ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= rows.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator.adaptive()),
            );
          }

          final row = rows[index];

          // ----- کارت متنی -----
          if (row.isText) {
            return _buildItemCard(context, row.items.first);
          }

          // ----- یک عکس تنها → تمام‌عرض -----
          if (row.items.length == 1) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: _buildGridItemCard(context, row.items[0]),
              ),
            );
          }

          // ----- دو عکس → کنار هم -----
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              height: 170,
              child: Row(
                children: [
                  Expanded(child: _buildGridItemCard(context, row.items[0])),
                  const SizedBox(width: 12),
                  Expanded(child: _buildGridItemCard(context, row.items[1])),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
//   Widget _buildMixedList(BuildContext context, CategoryState state) {
//     final items = state.categoryItems;
//     final showLoader = state.hasMore;
//
//     return Expanded(
//       child: ListView.builder(
//         controller: _scrollController,
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         itemCount: items.length + (showLoader ? 1 : 0),
//         itemBuilder: (context, index) {
//           if (index >= items.length) {
//             return const Padding(
//               padding: EdgeInsets.symmetric(vertical: 16),
//               child: Center(child: CircularProgressIndicator.adaptive()),
//             );
//           }
//
//           final item = items[index];
//
//           // فقط عکس → مربعی تمام‌عرض (یا دو تا کنار هم اگر خواستی بعداً)
//           if (_isImageOnly(item)) {
//             return _buildImageOnlyListCard(context, item);
//           }
//
//           // بقیه → کارت لیستی
//           return _buildItemCard(context, item);
//         },
//       ),
//     );
//   }

// ----- فقط لیست -----
  Widget _buildPureList(BuildContext context, CategoryState state) {
    final items = state.categoryItems;
    final showLoader = state.hasMore;

    return Expanded(
      child: ListView.builder(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: items.length + (showLoader ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator.adaptive()),
            );
          }
          return _buildItemCard(context, items[index]);
        },
      ),
    );
  }

// ----- فقط مربعی -----
  Widget _buildPureGrid(BuildContext context, CategoryState state) {
    final colorScheme = Theme.of(context).colorScheme;
    final itemsWithImage =
    state.categoryItems.where((e) => _isValid(e.image_url)).toList();

    if (itemsWithImage.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            'هیچ آیتمی با عکس وجود ندارد',
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return Expanded(
      child: GridView.builder(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemCount: itemsWithImage.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= itemsWithImage.length) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          return _buildGridItemCard(context, itemsWithImage[index]);
        },
      ),
    );
  }

// کارت فقط‌عکس برای حالت ترکیبی (ارتفاع ثابت)
  Widget _buildImageOnlyListCard(BuildContext context, CategoryItemModel item) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => CategoryItemDetail.show(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 220,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outlineVariant.withOpacity(0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          item.image_url!,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => ColoredBox(
            color: colorScheme.surfaceVariant,
            child: Icon(Typicons.picture, color: colorScheme.onSurfaceVariant),
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return ColoredBox(
              color: colorScheme.surfaceVariant,
              child: const Center(
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
            );
          },
        ),
      ),
    );
  }
  // Widget _buildItemsList(BuildContext context, CategoryState state) {
  //   final colorScheme = Theme.of(context).colorScheme;
  //
  //   if (state.status == CategoryStatus.loadingFirstPage) {
  //     return Expanded(
  //       child: Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             const CircularProgressIndicator.adaptive(),
  //             const SizedBox(height: 16),
  //             Text(
  //               'در حال بارگذاری آیتم‌ها...',
  //               style: TextStyle(color: colorScheme.onBackground),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   if (state.categoryItems.isEmpty) {
  //     return Expanded(
  //       child: Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(
  //               Entypo.inbox,
  //               size: 60,
  //               color: colorScheme.onSurfaceVariant,
  //             ),
  //             const SizedBox(height: 12),
  //             Text(
  //               'هیچ آیتمی در این دسته‌بندی وجود ندارد',
  //               style: TextStyle(
  //                 color: colorScheme.onSurfaceVariant,
  //                 fontSize: 14,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   // ✅ برای حالت لیست: همه آیتم‌ها
  //   if (_isListView) {
  //     int childCount = state.categoryItems.length;
  //     if (state.hasMore) childCount += 1;
  //
  //     return Expanded(
  //       child: ListView.builder(
  //         controller: _scrollController,
  //         physics: const BouncingScrollPhysics(),
  //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //         itemCount: childCount,
  //         itemBuilder: (context, index) {
  //           if (index >= state.categoryItems.length) {
  //             return const Padding(
  //               padding: EdgeInsets.symmetric(vertical: 16),
  //               child: Center(
  //                 child: CircularProgressIndicator.adaptive(),
  //               ),
  //             );
  //           }
  //           final item = state.categoryItems[index];
  //           return _buildItemCard(context, item);
  //         },
  //       ),
  //     );
  //   }
  //
  //   // ✅ برای حالت گرید: فقط آیتم‌هایی که عکس دارند
  //   final itemsWithImage = state.categoryItems
  //       .where((item) => _isValid(item.image_url))
  //       .toList();
  //
  //   if (itemsWithImage.isEmpty) {
  //     return Expanded(
  //       child: Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(
  //               Entypo.inbox,
  //               size: 60,
  //               color: colorScheme.onSurfaceVariant,
  //             ),
  //             const SizedBox(height: 12),
  //             Text(
  //               'هیچ آیتمی با عکس وجود ندارد',
  //               style: TextStyle(
  //                 color: colorScheme.onSurfaceVariant,
  //                 fontSize: 14,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   int childCount = itemsWithImage.length;
  //   if (state.hasMore) childCount += 1;
  //
  //   return Expanded(
  //     child: GridView.builder(
  //       controller: _scrollController,
  //       physics: const BouncingScrollPhysics(),
  //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //         crossAxisCount: 2,
  //         crossAxisSpacing: 12,
  //         mainAxisSpacing: 12,
  //         childAspectRatio: 1.0,
  //       ),
  //       itemCount: childCount,
  //       itemBuilder: (context, index) {
  //         if (index >= itemsWithImage.length) {
  //           return const Center(
  //             child: CircularProgressIndicator.adaptive(),
  //           );
  //         }
  //         final item = itemsWithImage[index];
  //         return _buildGridItemCard(context, item);
  //       },
  //     ),
  //   );
  // }

// ✅ کارت حالت گرید (فقط عکس)
  Widget _buildGridItemCard(BuildContext context, CategoryItemModel item) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => CategoryItemDetail.show(context, item),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: colorScheme.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            item.image_url!,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: colorScheme.surfaceVariant,
                child: const Center(
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, CategoryItemModel item) {
    final colorScheme = Theme.of(context).colorScheme;

    final hasPrice = _isValid(item.price) && item.price != '0';
    final hasDescription = _isValid(item.description);
    final hasImage = _isValid(item.image_url);
    final hasTitle = _isValid(item.title);

    if (!hasTitle && !hasDescription && !hasPrice && !hasImage) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => CategoryItemDetail.show(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: colorScheme.outlineVariant.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,  // ← اینجا
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildNetworkImage(item.image_url!),
                ),
              if (hasImage) const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasTitle)
                      Text(
                        item.title!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (hasTitle && hasDescription) const SizedBox(height: 6),
                    if (hasDescription)
                      Text(
                        item.description!,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if ((hasTitle || hasDescription) && hasPrice)
                      const SizedBox(height: 8),
                    if (hasPrice)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Typicons.tag,
                              size: 14,
                              color: Colors.green,
                            ),
                            SizedBox(width: 7,),
                            Text(
                              _formatPrice(item.price),
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Typicons.right_open,
                  size: 18,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildNetworkImage(String imageUrl) {
    final colorScheme = Theme.of(context).colorScheme;

    return Image.network(
      imageUrl,
      width: 80,
      height: 80,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderImage() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Typicons.picture,
        color: colorScheme.onSurfaceVariant,
        size: 30,
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null || price == 'NULL' || price == '') return '';
    String priceStr = price.toString().replaceAll(RegExp(r'[^0-9]'), '');
    if (priceStr.isEmpty) return '';
    try {
      final number = int.parse(priceStr);
      final formatter = NumberFormat('#,###');
      return formatter.format(number);
    } catch (_) {
      return priceStr;
    }
  }
}


class CategoryItemDetail extends StatelessWidget {
  final CategoryItemModel item;

  const CategoryItemDetail({
    super.key,
    required this.item,
  });

  static Future<void> show(BuildContext context, CategoryItemModel item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => CategoryItemDetail(item: item),
    );
  }

  // ✅ متد کمکی برای بررسی null یا خالی بودن
  bool _isValid(String? value) {
    return value != null && value.isNotEmpty && value != 'NULL';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // ✅ بررسی‌ها
    final hasPrice = _isValid(item.price) && item.price != '0';
    final hasLink = _isValid(item.click_url);
    final hasDescription = _isValid(item.description);
    final hasImage = _isValid(item.image_url);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: colorScheme.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // نشانگر کشویی
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
                margin: const EdgeInsets.only(bottom: 16),
              ),
            ),

            // ✅ تصویر با قابلیت زوم - فقط اگر وجود داشته باشد
            if (hasImage)
              _buildLargeImage(item.image_url!, context),

            if (hasImage) const SizedBox(height: 20),

            // ✅ عنوان - فقط اگر وجود داشته باشد
            if (_isValid(item.title))
              Text(
                item.title!,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onBackground,
                ),
                textAlign: TextAlign.right,
              ),

            if (_isValid(item.title)) const SizedBox(height: 12),

            // ✅ برچسب قیمت - فقط اگر وجود داشته باشد
            if (hasPrice)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Typicons.tag,
                          size: 16,
                          color: Colors.green,
                        ),
                        Text(
                          _formatPrice(item.price),
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

            if (hasPrice) const SizedBox(height: 16),

            // ✅ توضیحات - فقط اگر وجود داشته باشد
            if (hasDescription)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'توضیحات',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      textAlign: TextAlign.right,
                      item.description!,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),

            if (hasDescription) const SizedBox(height: 20),

            // ✅ دکمه‌ها
            Row(
              children: [
                // ✅ دکمه باز کردن لینک - فقط اگر لینک داشته باشد
                if (hasLink)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        LaunchUtil.launchWeb(
                          item.click_url!,
                          item.$id ?? '',
                        );
                      },
                      icon: const Icon(Entypo.link),
                      label: const Text('باز کردن لینک'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                // ✅ فاصله بین دکمه‌ها - فقط اگر لینک وجود داشته باشد
                if (hasLink) const SizedBox(width: 12),

                // ✅ دکمه بستن - همیشه نمایش داده می‌شود
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    label: const Text('بستن'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ✅ ویجت نمایش تصویر با ابعاد طبیعی و قابلیت زوم
  Widget _buildLargeImage(String imageUrl, BuildContext context) {
    return _ImageWithNaturalSize(
      imageUrl: imageUrl,
      maxHeight: 500,
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null || price == 'NULL' || price == '') return '';
    String priceStr = price.toString().replaceAll(RegExp(r'[^0-9]'), '');
    if (priceStr.isEmpty) return '';
    try {
      final number = int.parse(priceStr);
      final formatter = NumberFormat('#,###');
      return formatter.format(number);
    } catch (_) {
      return priceStr;
    }
  }
}

// ============================================
// ✅ ویجت کمکی برای تشخیص ابعاد تصویر با قابلیت زوم
// ============================================

class _ImageWithNaturalSize extends StatefulWidget {
  final String imageUrl;
  final double maxHeight;

  const _ImageWithNaturalSize({
    required this.imageUrl,
    this.maxHeight = 400,
  });

  @override
  State<_ImageWithNaturalSize> createState() => _ImageWithNaturalSizeState();
}

class _ImageWithNaturalSizeState extends State<_ImageWithNaturalSize> {
  Size? _imageSize;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImageSize();
  }

  Future<void> _loadImageSize() async {
    try {
      final completer = Completer<Size>();
      final image = NetworkImage(widget.imageUrl);
      image.resolve(ImageConfiguration.empty).addListener(
        ImageStreamListener(
              (info, _) {
            if (!completer.isCompleted) {
              completer.complete(Size(
                info.image.width.toDouble(),
                info.image.height.toDouble(),
              ));
            }
          },
          onError: (_, __) {
            if (!completer.isCompleted) {
              completer.completeError('Error loading image');
            }
          },
        ),
      );

      final size = await completer.future;
      if (mounted) {
        setState(() {
          _imageSize = size;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (_imageSize == null) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Typicons.picture,
          color: colorScheme.onSurfaceVariant,
          size: 60,
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width - 40;
    final aspectRatio = _imageSize!.width / _imageSize!.height;
    final calculatedHeight = screenWidth / aspectRatio;
    final finalHeight = calculatedHeight.clamp(200.0, widget.maxHeight);

    // ✅ استفاده از InteractiveViewer برای قابلیت زوم
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: InteractiveViewer(
        minScale: 0.8,
        maxScale: 4.0,
        child: Image.network(
          widget.imageUrl,
          width: double.infinity,
          height: finalHeight,
          fit: BoxFit.contain,
          errorBuilder: (_, _, ___) => Container(
            height: 250,
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Typicons.picture,
              color: colorScheme.onSurfaceVariant,
              size: 60,
            ),
          ),
        ),
      ),
    );
  }
}
