import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class ImageLoader extends StatelessWidget {
  final String? url;
  final bool useLoading;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;

  // ✅ پارامتر برای کنترل تغییر رنگ بر اساس تم
  final bool? changeColorByTheme;
  final Color? lightModeColor;
  final Color? darkModeColor;

  const ImageLoader(
    this.url, {
    super.key,
    this.useLoading = true,
    this.width,
    this.height,
    this.fit,
    this.color,
    this.changeColorByTheme = false,
    this.lightModeColor,
    this.darkModeColor,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ اگر URL null یا خالی باشد، جایگزین نمایش بده
    if (url == null || url!.isEmpty) {
      return Container(
        width: width ?? 100,
        height: height ?? 100,
        color: Colors.grey.withOpacity(0.2),
        child: const Center(
          child: Text('No Image URL', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    // اگر changeColorByTheme فعال باشد، عکس با تغییر رنگ نمایش داده می‌شود
    if (changeColorByTheme == true) {
      return _buildWithColor(context, url!);
    }

    // در غیر این صورت عکس بدون تغییر رنگ نمایش داده می‌شود
    return _buildSimple(context, url!);
  }

  // ============================================
  // 🌐 روی Web از Image.network (CORS نمی‌خواد)
  // 📱 روی موبایل از CachedNetworkImage
  // ============================================
  Widget _buildSimple(BuildContext context, String imageUrl) {
    if (kIsWeb) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit ?? BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _buildLoadingWidget(context);
        },
        errorBuilder: (_, __, ___) => _buildErrorWidget(context),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit ?? BoxFit.cover,
      placeholder: (context, _) => _buildLoadingWidget(context),
      errorWidget: (_, __, ___) => _buildErrorWidget(context),
    );
  }

  // ============================================
  // ✅ عکس با تغییر رنگ بر اساس تم
  // ============================================
  Widget _buildWithColor(BuildContext context, String imageUrl) {
    return ValueListenableBuilder(
      valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, themeMode, child) {
        final themeColor = _getThemeColor(themeMode);

        return ColorFiltered(
          colorFilter: ColorFilter.mode(
            themeColor ?? Colors.transparent,
            BlendMode.srcIn,
          ),
          child: kIsWeb
              ? Image.network(
                  imageUrl,
                  width: width,
                  height: height,
                  fit: fit ?? BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return _buildLoadingWidget(context);
                  },
                  errorBuilder: (_, __, ___) => _buildErrorWidget(context),
                )
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: width,
                  height: height,
                  fit: fit ?? BoxFit.cover,
                  placeholder: (context, _) => _buildLoadingWidget(context),
                  errorWidget: (_, __, ___) => _buildErrorWidget(context),
                ),
        );
      },
    );
  }

  // ============================================
  // ✅ محاسبه رنگ بر اساس تم
  // ============================================
  Color? _getThemeColor(AdaptiveThemeMode themeMode) {
    if (changeColorByTheme != true) return color;

    final isDark = themeMode == AdaptiveThemeMode.dark;

    if (isDark) return darkModeColor ?? Colors.white;
    return lightModeColor ?? Colors.black;
  }

  // ============================================
  // ✅ ویجت خطا (ساده، بدون overflow)
  // ============================================
  Widget _buildErrorWidget(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      color: isDark
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.05),
      alignment: Alignment.center,
      child: Icon(Icons.broken_image, color: Colors.grey.shade500, size: 24),
    );
  }

  // ============================================
  // ✅ ویجت لودینگ (تم‌ساز با روشن/تاریک)
  // ============================================
  Widget _buildLoadingWidget(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width ?? 340,
      height: height ?? 280,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.06)
            : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}
