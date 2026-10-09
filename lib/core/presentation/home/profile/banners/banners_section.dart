import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';

import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/image_loader.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/multi_link_sheet.dart';

class BannersSection extends StatefulWidget {
  final List<BannerModel> banners;
  final bool isGrey;

  const BannersSection({super.key, required this.banners, this.isGrey = false});

  @override
  State<BannersSection> createState() => _BannersSectionState();
}

class _BannersSectionState extends State<BannersSection> {
  late final ScrollController _scrollController;
  int _currentPage = 0;

  final Map<int, double> _imageAspectRatios = {};

  static const double _gap = 16.0;
  static const double _radius = 28.0;

  bool _isAnimating = false;
  Timer? _scrollEndTimer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _preloadImageDimensions();
  }

  @override
  void dispose() {
    _scrollEndTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // ============================================
  // پیش‌بارگذاری ابعاد عکس‌ها
  // ============================================
  void _preloadImageDimensions() async {
    for (int i = 0; i < widget.banners.length; i++) {
      final url = widget.banners[i].image_url;
      if (url == null || url.isEmpty) continue;

      final aspectRatio = await _getImageAspectRatio(url);
      if (aspectRatio != null && mounted) {
        setState(() => _imageAspectRatios[i] = aspectRatio);
      }
    }
  }

  Future<double?> _getImageAspectRatio(String url) async {
    try {
      final completer = Completer<ui.Image>();
      // 🔁 از کش یکسان ImageLoader استفاده می‌کنیم تا دوباره دانلود نشود
      final stream = CachedNetworkImageProvider(
        url,
      ).resolve(const ImageConfiguration());

      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (info, _) {
          if (!completer.isCompleted) completer.complete(info.image);
          stream.removeListener(listener);
        },
        onError: (error, _) {
          if (!completer.isCompleted) completer.completeError(error);
          stream.removeListener(listener);
        },
      );
      stream.addListener(listener);

      final image = await completer.future;
      return image.width / image.height;
    } catch (_) {
      return null;
    }
  }

  // ============================================
  // 📐 ارتفاع نسبتی بر اساس پلتفرم
  // ============================================
  double _bannerHeight(BuildContext context) {
    final screenWidth = context.screenWidth;
    final screenHeight = MediaQuery.of(context).size.height;

    // 📱 موبایل
    if (screenWidth <= 450) {
      return 260;
    }

    // 📱 تبلت: نسبتی از عرض
    if (screenWidth <= 800) {
      return (screenWidth * 0.5).clamp(260.0, 380.0);
    }

    // 💻 دسکتاپ: نسبتی از عرض با محدودیت
    final byWidth = screenWidth * 0.28;
    final byHeight = screenHeight * 0.55;

    return byWidth.clamp(400.0, 550.0).clamp(0.0, byHeight);
  }

  // ============================================
  // 📏 حداکثر عرض مجاز هر بنر (بر اساس پلتفرم)
  // ============================================
  double _maxBannerWidth(BuildContext context) {
    final screenWidth = context.screenWidth;

    if (screenWidth <= 450) {
      return screenWidth * 0.75;
    }
    if (screenWidth <= 800) {
      return screenWidth * 0.6;
    }
    // 💻 دسکتاپ: 45% عرض، حداکثر 900
    return (screenWidth * 0.45).clamp(0.0, 900.0);
  }

  // ============================================
  // 📏 حداقل عرض مجاز
  // ============================================
  double _minBannerWidth(BuildContext context) {
    final screenWidth = context.screenWidth;
    if (screenWidth <= 450) return screenWidth * 0.3;
    return screenWidth * 0.25;
  }

  // ============================================
  // 📏 عرض متغیر بر اساس نسبت ابعاد
  // ============================================
  double _bannerWidth(BuildContext context, int index) {
    final height = _bannerHeight(context);
    final aspectRatio = _imageAspectRatios[index];

    final maxWidth = _maxBannerWidth(context);
    final minWidth = _minBannerWidth(context);

    if (aspectRatio == null || aspectRatio <= 0) {
      return maxWidth;
    }

    final width = height * aspectRatio;
    return width.clamp(minWidth, maxWidth);
  }

  // ============================================
  // اسکرول به آیتم مشخص (وسط‌چین دقیق)
  // ============================================
  Future<void> _scrollToIndex(int index, {bool animate = true}) async {
    if (index < 0 || index >= widget.banners.length) return;
    if (!_scrollController.hasClients) return;

    _isAnimating = true;

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = _bannerWidth(context, index);
    final maxPossibleWidth = _maxBannerWidth(context);
    final horizontalPadding = (screenWidth - maxPossibleWidth) / 2;

    // مجموع عرض‌های قبلی
    double offset = 0;
    for (int i = 0; i < index; i++) {
      offset += _bannerWidth(context, i) + _gap;
    }

    // محاسبه دقیق وسط‌چین
    final itemCenterInContent = offset + itemWidth / 2;
    final targetOffset =
        itemCenterInContent - screenWidth / 2 + horizontalPadding;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final clampedOffset = targetOffset.clamp(0.0, maxScroll);

    if (animate) {
      await _scrollController.animateTo(
        clampedOffset,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.jumpTo(clampedOffset);
    }

    _scrollEndTimer?.cancel();
    _scrollEndTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) _isAnimating = false;
    });
  }

  // ============================================
  // پیدا کردن آیتم فعال (نزدیک‌ترین به مرکز)
  // ============================================
  int _findCurrentIndex() {
    if (!_scrollController.hasClients) return 0;

    final screenWidth = MediaQuery.of(context).size.width;
    final maxPossibleWidth = _maxBannerWidth(context);
    final horizontalPadding = (screenWidth - maxPossibleWidth) / 2;

    final viewportCenter = _scrollController.offset + screenWidth / 2;

    int closestIndex = 0;
    double closestDistance = double.infinity;

    double accumulated = horizontalPadding;
    for (int i = 0; i < widget.banners.length; i++) {
      final itemWidth = _bannerWidth(context, i);
      final itemCenter = accumulated + itemWidth / 2;
      final distance = (itemCenter - viewportCenter).abs();

      if (distance < closestDistance) {
        closestDistance = distance;
        closestIndex = i;
      }
      accumulated += itemWidth + _gap;
    }
    return closestIndex;
  }

  // ============================================
  // next / prev
  // ============================================
  void _next() {
    if (_currentPage < widget.banners.length - 1) {
      final newIndex = _currentPage + 1;
      setState(() => _currentPage = newIndex);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(newIndex);
      });
    }
  }

  void _prev() {
    if (_currentPage > 0) {
      final newIndex = _currentPage - 1;
      setState(() => _currentPage = newIndex);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(newIndex);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    final height = _bannerHeight(context);
    final screenWidth = context.screenWidth;
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = widget.isGrey
        ? colorScheme.surfaceTint.withOpacity(0.04)
        : colorScheme.background;

    // padding ثابت بر اساس حداکثر عرض مجاز
    final maxPossibleWidth = _maxBannerWidth(context);
    final horizontalPadding = (screenWidth - maxPossibleWidth) / 2;

    return Container(
      color: bgColor,
      padding: EdgeInsets.symmetric(vertical: context.isDesktop ? 90 : 32),
      child: Column(
        children: [
          SizedBox(
            height: height + 40,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // ===== ListView افقی =====
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (_isAnimating) return false;

                    if (notification is ScrollEndNotification) {
                      _scrollEndTimer?.cancel();
                      _scrollEndTimer = Timer(
                        const Duration(milliseconds: 150),
                        () {
                          if (!mounted || _isAnimating) return;
                          final idx = _findCurrentIndex();
                          if (idx != _currentPage) {
                            setState(() => _currentPage = idx);
                          }
                        },
                      );
                    }
                    return false;
                  },
                  child: ListView.separated(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 20,
                    ),
                    itemCount: widget.banners.length,
                    separatorBuilder: (_, __) => const SizedBox(width: _gap),
                    itemBuilder: (context, index) {
                      final banner = widget.banners[index];
                      final width = _bannerWidth(context, index);

                      return SizedBox(
                        width: width,
                        height: height,
                        child: _BannerItem(
                          banner: banner,
                          height: height,
                          width: width,
                          radius: _radius,
                        ),
                      );
                    },
                  ),
                ),

                // ===== دکمه‌های چپ/راست =====
                if (_currentPage > 0)
                  Positioned(
                    left: 16,
                    child: _ArrowButton(icon: Typicons.left_open, onTap: _prev),
                  ),

                if (_currentPage < widget.banners.length - 1)
                  Positioned(
                    right: 16,
                    child: _ArrowButton(
                      icon: Typicons.right_open,
                      onTap: _next,
                    ),
                  ),
              ],
            ),
          ),

          // ===== indicators =====
          if (widget.banners.length > 1) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.banners.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == i ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================
// آیتم بنر
// ============================================
class _BannerItem extends StatelessWidget {
  final BannerModel banner;
  final double height;
  final double width;
  final double radius;

  const _BannerItem({
    required this.banner,
    required this.height,
    required this.width,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = banner.image_url ?? '';
    if (imageUrl.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final links = MultiLink.parseList(banner.link_url);

    return GestureDetector(
      onTap: links.isEmpty
          ? null
          : () => MultiLinkSheet.show(
              context,
              links: links,
              entityId: banner.id ?? '',
              title: 'لینک‌های بنر',
            ),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.35)
                  : Theme.of(context).colorScheme.primary.withOpacity(0.12),
              blurRadius: 24,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ImageLoader(
            imageUrl,
            width: width,
            height: height,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// ============================================
// دکمه فلش
// ============================================
class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(50),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark
                ? Colors.black.withOpacity(0.55)
                : Colors.white.withOpacity(0.9),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 24,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
