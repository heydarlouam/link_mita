import 'package:flutter/material.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';

import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';

import 'package:link_mita/core/presentation/home/profile/widget_global/image_loader.dart';


import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/multi_link_sheet.dart';

class BannersSection extends StatefulWidget {
  final List<BannerModel> banners;
  final bool isGrey;

  const BannersSection({
    super.key,
    required this.banners,
    this.isGrey = false,
  });

  @override
  State<BannersSection> createState() => _BannersSectionState();
}

class _BannersSectionState extends State<BannersSection> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
  }
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < widget.banners.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prev() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();

    final height = context.isDisplayLargeThanTablet ? 420.0 : 260.0;
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = widget.isGrey
        ? colorScheme.surfaceTint.withOpacity(0.04)
        : colorScheme.background;

    return Container(
      // 🎨 پس‌زمینه (مثل HomeBackground ولی بدون padding افقی)
      color: bgColor,
      padding: EdgeInsets.symmetric(
        vertical: context.isDisplayLargeThanTablet ? 90 : 32,
        // horizontal: 0  ← دیگه فاصله افقی نداره
      ),
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ===== اسلایدر تمام عرض =====
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.banners.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, index) {
                    final banner = widget.banners[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: _BannerItem(banner: banner, height: height),
                    );
                  },
                ),

                if (_currentPage > 0)
                  Positioned(
                    left: 16,
                    child: _ArrowButton(
                      icon: Typicons.left_open,
                      onTap: _prev,
                    ),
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
// آیتم بنر (مستطیلی + کلیک → لینک)
// ============================================
class _BannerItem extends StatelessWidget {
  final BannerModel banner;
  final double height;

  const _BannerItem({required this.banner, required this.height});

  @override
  Widget build(BuildContext context) {
    final imageUrl = banner.image_url ?? '';
    if (imageUrl.isEmpty) return const SizedBox.shrink();

    // final linkUrl = banner.link_url ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 🆕 پارس لینک‌ها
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.4)
                  : Colors.grey.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ImageLoader(
            imageUrl,
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// ============================================
// دکمه فلش چپ/راست (آیکون Typicons)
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

