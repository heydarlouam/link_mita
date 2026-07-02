import 'dart:async';
import 'package:appwrite/appwrite.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (context) => HomeBloc(),
        child: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeView();
  }
}

// ============================================================
// HOME VIEW - STATEFUL FOR BOTTOMSHEET CONTROL
// ============================================================

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with AutomaticKeepAliveClientMixin {
  bool _isBottomSheetOpen = false;
  String? _currentType;
  bool _isProcessing = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'tmlink',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<HomeBloc>().add(RefreshDataEvent());
            },
            tooltip: 'بارگذاری مجدد',
          ),
        ],
      ),
      body: BlocConsumer<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state.status == HomeStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
            _isProcessing = false;
          }

          // فقط برای به‌روزرسانی UI وقتی آیتم‌ها بارگذاری می‌شوند
          if (state.status == HomeStatus.loaded &&
              _currentType != null &&
              !_isBottomSheetOpen &&
              _isProcessing) {
            _isProcessing = false;
          }
        },
        builder: (context, state) {
          if (state.status == HomeStatus.loadingCategories &&
              state.menuCategories.isEmpty &&
              state.portfolioCategories.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('در حال بارگذاری...'),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'انتخاب کنید',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'برای مشاهده آیتم‌ها روی هر کدام کلیک کنید',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: _buildMainCard(
                        title: 'منوها',
                        subtitle: '${state.menuCategories.length} دسته‌بندی',
                        icon: Icons.menu_book,
                        color: Colors.deepPurple,
                        onTap: () => _handleCardTap(context, 'menu'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMainCard(
                        title: 'نمونه کارها',
                        subtitle: '${state.portfolioCategories.length} دسته‌بندی',
                        icon: Icons.work_history,
                        color: Colors.orange,
                        onTap: () => _handleCardTap(context, 'portfolio'),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'برای مشاهده جزئیات روی هر بخش کلیک کنید',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleCardTap(BuildContext context, String type) {
    if (_isBottomSheetOpen || _isProcessing) return;

    final bloc = context.read<HomeBloc>();
    final state = bloc.state;

    final categories = type == 'menu'
        ? state.menuCategories
        : state.portfolioCategories;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            type == 'menu'
                ? 'هیچ دسته‌بندی منویی وجود ندارد'
                : 'هیچ دسته‌بندی نمونه کاری وجود ندارد',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_currentType == type && _isBottomSheetOpen) {
      return;
    }

    _currentType = type;
    _isProcessing = true;
    final firstCategory = categories.first;

    // ارسال رویداد انتخاب
    bloc.add(SelectCategoryEvent(
      categoryId: firstCategory['\$id'],
      type: type,
    ));

    // بلافاصله BottomSheet را باز کن
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _showBottomSheet(context, type);
        _isProcessing = false;
      }
    });
  }

  void _showBottomSheet(BuildContext context, String type) {
    if (_isBottomSheetOpen) return;
    if (!mounted) {
      _isProcessing = false;
      return;
    }

    _isBottomSheetOpen = true;

    final bloc = context.read<HomeBloc>();
    final state = bloc.state;

    final categories = type == 'menu'
        ? state.menuCategories
        : state.portfolioCategories;

    if (categories.isEmpty) {
      _isBottomSheetOpen = false;
      _isProcessing = false;
      return;
    }

    // اگر دسته‌بندی انتخاب شده با نوع همخوانی ندارد، اولین دسته‌بندی را انتخاب کن
    String? selectedId = state.selectedCategoryId;
    if (selectedId == null || state.selectedType != type) {
      selectedId = categories.first['\$id'];
      // اگر دسته‌بندی انتخاب نشده یا اشتباه است، آن را تصحیح کن
      if (state.selectedCategoryId != selectedId) {
        bloc.add(SelectCategoryEvent(
          categoryId: selectedId!,
          type: type,
        ));
      }
    }

    final title = type == 'menu' ? '📋 منوها' : '💼 نمونه کارها';
    final icon = type == 'menu'
        ? Icons.menu_book
        : Icons.work_history;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, currentState) {
              if (!mounted) return const SizedBox.shrink();

              final currentCategories = type == 'menu'
                  ? currentState.menuCategories
                  : currentState.portfolioCategories;

              if (currentCategories.isEmpty) {
                return Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: const Center(
                    child: Text('هیچ دسته‌بندی وجود ندارد'),
                  ),
                );
              }

              // پیدا کردن آیتم انتخاب شده
              String? currentSelectedId = currentState.selectedCategoryId;
              if (currentSelectedId != null &&
                  !currentCategories.any((cat) => cat['\$id'] == currentSelectedId)) {
                currentSelectedId = currentCategories.first['\$id'];
              }

              return Container(
                height: MediaQuery.of(context).size.height * 0.9,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              icon,
                              color: Colors.deepPurple,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${currentCategories.length} دسته‌بندی',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              _isBottomSheetOpen = false;
                              _currentType = null;
                              _isProcessing = false;
                              Navigator.pop(context);
                            },
                            child: const Text('بستن'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Container(
                      height: 80,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: currentCategories.length,
                        itemBuilder: (context, index) {
                          final category = currentCategories[index];
                          final isSelected = currentSelectedId == category['\$id'];

                          return GestureDetector(
                            onTap: () {
                              if (currentSelectedId != category['\$id']) {
                                bloc.add(ChangeCategoryEvent(
                                  category['\$id'],
                                ));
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
                                    ? Colors.deepPurple
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.deepPurple
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Row(
                                  children: [
                                    Icon(
                                      icon,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      category['name_fa']?.toString() ?? 'بدون نام',
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '📦 ${currentState.selectedCategoryName ?? "آیتم‌ها"}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${currentState.categoryItems.length} آیتم',
                              style: TextStyle(
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _buildItemsList(
                        context,
                        isBottomSheet: true,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).then((_) {
      if (mounted) {
        _isBottomSheetOpen = false;
        _currentType = null;
        _isProcessing = false;
      }
    });
  }

  // بقیه متدها به همین شکل باقی می‌مانند...
  Widget _buildItemsList(BuildContext context, {bool isBottomSheet = false}) {
    if (!mounted) return const SizedBox.shrink();

    final state = context.watch<HomeBloc>().state;
    final bloc = context.read<HomeBloc>();

    final controller = isBottomSheet
        ? bloc.bottomSheetController
        : bloc.scrollController;

    if (state.status == HomeStatus.loadingFirstPage) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('در حال بارگذاری...'),
          ],
        ),
      );
    }

    if (state.categoryItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'هیچ آیتمی در این دسته‌بندی وجود ندارد',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    int childCount = state.categoryItems.length;
    if (state.hasMore) {
      childCount += 1;
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent - 200) {
          bloc.add(LoadMoreItemsEvent());
        }
        return false;
      },
      child: CustomScrollView(
        controller: controller,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                if (index >= state.categoryItems.length) {
                  if (state.status == HomeStatus.loadingMore) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }

                final item = state.categoryItems[index];
                return _buildItemCard(context, item);
              },
              childCount: childCount,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.8),
              color,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 120,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text(
                        'مشاهده',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white.withOpacity(0.8),
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, Map<String, dynamic> item) {
    if (item.isEmpty ||
        item['title'] == null ||
        item['title'] == 'NULL' ||
        item['title'] == '') {
      return const SizedBox.shrink();
    }

    final imageUrl = item['image_url'] as String?;
    final price = item['price'];
    final hasPrice = price != null && price != 'NULL' && price != 0;
    final link = item['click_url'] as String?;
    final hasLink = link != null && link != 'NULL' && link.isNotEmpty;
    final title = item['title']?.toString() ?? 'بدون عنوان';
    final description = item['description']?.toString();
    final isActive = item['is_active'] == true;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (hasLink) {
              print('🔗 Open link: $link');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('باز کردن: $title'),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildNetworkImage(imageUrl),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      if (description != null &&
                          description != 'NULL' &&
                          description != '')
                        Text(
                          description,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (hasPrice)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.attach_money,
                                    size: 14,
                                    color: Colors.green,
                                  ),
                                  Text(
                                    _formatPrice(price),
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isActive ? 'فعال' : 'غیرفعال',
                              style: TextStyle(
                                color: isActive
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (hasLink)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.deepPurple,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.image_not_supported,
        color: Colors.grey.shade400,
        size: 30,
      ),
    );
  }

  Widget _buildNetworkImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty || imageUrl == 'NULL') {
      return _buildPlaceholderImage();
    }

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
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          ),
        );
      },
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
// ============================================================
// BLOC - SINGLE SOURCE OF TRUTH
// ============================================================

enum HomeStatus {
  initial,
  loadingCategories,
  loadingFirstPage,
  loadingMore,
  loaded,
  error,
}

class HomeState extends Equatable {
  final HomeStatus status;
  final List<Map<String, dynamic>> menuCategories;
  final List<Map<String, dynamic>> portfolioCategories;
  final List<Map<String, dynamic>> categoryItems;
  final String? selectedCategoryId;
  final String? selectedCategoryName;
  final String? selectedType;
  final int offset;
  final bool hasMore;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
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

  HomeState copyWith({
    HomeStatus? status,
    List<Map<String, dynamic>>? menuCategories,
    List<Map<String, dynamic>>? portfolioCategories,
    List<Map<String, dynamic>>? categoryItems,
    String? selectedCategoryId,
    String? selectedCategoryName,
    String? selectedType,
    int? offset,
    bool? hasMore,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      menuCategories: menuCategories ?? this.menuCategories,
      portfolioCategories: portfolioCategories ?? this.portfolioCategories,
      categoryItems: categoryItems ?? this.categoryItems,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedCategoryName: selectedCategoryName ?? this.selectedCategoryName,
      selectedType: selectedType ?? this.selectedType,
      offset: offset ?? this.offset,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage ?? this.errorMessage,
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

// ============================================================
// EVENTS - MINIMAL AND CLEAN
// ============================================================

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategoriesEvent extends HomeEvent {}

class SelectCategoryEvent extends HomeEvent {
  final String categoryId;
  final String type;

  const SelectCategoryEvent({
    required this.categoryId,
    required this.type,
  });

  @override
  List<Object?> get props => [categoryId, type];
}

class LoadMoreItemsEvent extends HomeEvent {}

class ChangeCategoryEvent extends HomeEvent {
  final String categoryId;

  const ChangeCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class RefreshDataEvent extends HomeEvent {}

// ============================================================
// BLOC IMPLEMENTATION - CLEAN AND STABLE
// ============================================================

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final Client client;
  final Databases databases;

  static const endpoint = 'https://p.tmapp.ir/v1';
  static const projectId = '6a33c3ab002a69762b8d';
  static const dbId = '6a33c3d8002c94b1221a';
  static const catTable = 'profile_categories';
  static const itemTable = 'category_items';
  static const int limit = 10;

  final ScrollController scrollController = ScrollController();
  final ScrollController bottomSheetController = ScrollController();

  bool _isLoadingMore = false;

  HomeBloc()
      : client = Client().setEndpoint(endpoint).setProject(projectId),
        databases = Databases(
          Client().setEndpoint(endpoint).setProject(projectId),
        ),
        super(const HomeState()) {
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<SelectCategoryEvent>(_onSelectCategory);
    on<LoadMoreItemsEvent>(_onLoadMore);
    on<ChangeCategoryEvent>(_onChangeCategory);
    on<RefreshDataEvent>(_onRefresh);

    scrollController.addListener(_onScroll);

    add(LoadCategoriesEvent());
  }

  @override
  Future<void> close() {
    try {
      scrollController.removeListener(_onScroll);
      scrollController.dispose();
    } catch (_) {}
    try {
      bottomSheetController.dispose();
    } catch (_) {}
    return super.close();
  }

  void _onScroll() {
    if (_isLoadingMore) return;
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      add(LoadMoreItemsEvent());
    }
  }

  // ================= LOAD CATEGORIES =================
  Future<void> _onLoadCategories(
      LoadCategoriesEvent event,
      Emitter<HomeState> emit,
      ) async {
    try {
      emit(state.copyWith(status: HomeStatus.loadingCategories));

      final res = await databases.listDocuments(
        databaseId: dbId,
        collectionId: catTable,
        queries: [Query.equal('is_active', true)],
      );

      final List<Map<String, dynamic>> allCategories =
      res.documents.map((e) => e.data).toList();

      final menuCategories =
      allCategories.where((c) => c['type'] == 'menu').toList();
      final portfolioCategories =
      allCategories.where((c) => c['type'] == 'portfolio').toList();

      if (!isClosed) {
        emit(state.copyWith(
          status: HomeStatus.loaded,
          menuCategories: menuCategories,
          portfolioCategories: portfolioCategories,
          errorMessage: null,
        ));
      }

      print('✅ Menu: ${menuCategories.length}, Portfolio: ${portfolioCategories.length}');
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'خطا در دریافت اطلاعات: ${e.toString()}',
        ));
      }
    }
  }

  // ================= SELECT CATEGORY =================
  Future<void> _onSelectCategory(
      SelectCategoryEvent event,
      Emitter<HomeState> emit,
      ) async {
    try {
      if (scrollController.hasClients) {
        scrollController.jumpTo(0);
      }
    } catch (_) {}

    try {
      if (bottomSheetController.hasClients) {
        bottomSheetController.jumpTo(0);
      }
    } catch (_) {}

    if (isClosed) return;

    emit(state.copyWith(
      status: HomeStatus.loadingFirstPage,
      selectedCategoryId: event.categoryId,
      selectedType: event.type,
      categoryItems: [],
      offset: 0,
      hasMore: true,
      errorMessage: null,
    ));

    await _fetchItems(event.categoryId, emit, reset: true);
  }

  // ================= LOAD MORE =================
  Future<void> _onLoadMore(
      LoadMoreItemsEvent event,
      Emitter<HomeState> emit,
      ) async {
    if (_isLoadingMore) return;
    if (!state.hasMore) return;
    if (state.status == HomeStatus.loadingFirstPage) return;
    if (state.status == HomeStatus.loadingMore) return;
    if (state.selectedCategoryId == null) return;
    if (state.categoryItems.isEmpty) return;

    _isLoadingMore = true;

    emit(state.copyWith(status: HomeStatus.loadingMore));

    await _fetchItems(state.selectedCategoryId!, emit);

    _isLoadingMore = false;
  }

  // ================= CHANGE CATEGORY =================
  Future<void> _onChangeCategory(
      ChangeCategoryEvent event,
      Emitter<HomeState> emit,
      ) async {
    if (state.selectedType == null) return;

    add(SelectCategoryEvent(
      categoryId: event.categoryId,
      type: state.selectedType!,
    ));
  }

  // ================= SHARED FETCH =================
  Future<void> _fetchItems(
      String categoryId,
      Emitter<HomeState> emit, {
        bool reset = false,
      }) async {
    try {
      final res = await databases.listDocuments(
        databaseId: dbId,
        collectionId: itemTable,
        queries: [
          Query.equal('profile_category_id', categoryId),
          Query.equal('is_active', true),
          Query.limit(limit),
          Query.offset(reset ? 0 : state.offset),
        ],
      );

      final allItems = res.documents.map((e) => e.data).toList();

      // فیلتر کردن آیتم‌ها با بررسی دقیق‌تر
      final validItems = allItems.where((item) {
        // عنوان نباید null یا خالی باشد
        final title = item['title'];
        if (title == null || title == 'NULL' || title == '') {
          return false;
        }

        // اگر image_url وجود دارد، باید معتبر باشد
        final imageUrl = item['image_url'];
        if (imageUrl != null && imageUrl != 'NULL' && imageUrl.isNotEmpty) {
          // وجود دارد و معتبر است
          return true;
        }

        // اگر image_url وجود ندارد یا null است، باز هم آیتم معتبر است (فقط با عنوان)
        return true;
      }).toList();

      final updatedItems = reset
          ? validItems
          : [...state.categoryItems, ...validItems];

      // دریافت نام دسته‌بندی
      final allCategories = [...state.menuCategories, ...state.portfolioCategories];
      final selected = allCategories.where(
            (cat) => cat['\$id'] == categoryId,
      );

      final selectedName = selected.isNotEmpty
          ? selected.first['name_fa']?.toString() ?? 'دسته‌بندی'
          : 'دسته‌بندی';

      if (!isClosed) {
        emit(state.copyWith(
          status: HomeStatus.loaded,
          categoryItems: updatedItems,
          offset: updatedItems.length,
          hasMore: validItems.length == limit,
          selectedCategoryName: selectedName,
          errorMessage: null,
        ));
      }

      print('✅ Items: ${validItems.length} items (Offset: ${updatedItems.length}, HasMore: ${validItems.length == limit})');
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'خطا در دریافت آیتم‌ها: ${e.toString()}',
        ));
      }
    }
  }
  // ================= REFRESH =================
  Future<void> _onRefresh(
      RefreshDataEvent event,
      Emitter<HomeState> emit,
      ) async {
    add(LoadCategoriesEvent());

    if (state.selectedCategoryId != null && state.selectedType != null) {
      add(SelectCategoryEvent(
        categoryId: state.selectedCategoryId!,
        type: state.selectedType!,
      ));
    }
  }
}