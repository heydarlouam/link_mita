import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

class ImageLoader extends StatefulWidget {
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
  State<ImageLoader> createState() => _ImageLoaderState();
}

class _ImageLoaderState extends State<ImageLoader> {
  // ✅ تابع تبدیل آدرس به HTTP یا HTTPS
  String _getValidUrl(String url) {
    // اگر آدرس از ArvanStorage است و HTTPS مشکل دارد، به HTTP تبدیل کن
    if (url.contains('arvanstorage.ir') && url.startsWith('https://')) {
      return url.replaceFirst('https://', 'http://');
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    // ✅ اگر URL null یا خالی باشد، هیچ چیزی نمایش نده
    if (widget.url == null || widget.url!.isEmpty) {
      debugPrint("❌ IMAGE URL IS NULL OR EMPTY");
      return Container(
        width: widget.width ?? 100,
        height: widget.height ?? 100,
        color: Colors.grey.withOpacity(0.2),
        child: const Center(
          child: Text(
            'No Image URL',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // ✅ تبدیل آدرس به فرمت صحیح
    final String validUrl = _getValidUrl(widget.url!);
    debugPrint("🖼️ LOADING IMAGE: $validUrl");

    // اگر changeColorByTheme فعال باشد، عکس با تغییر رنگ نمایش داده می‌شود
    if (widget.changeColorByTheme == true) {
      return _buildImageWithColor(validUrl);
    }

    // در غیر این صورت عکس بدون تغییر رنگ نمایش داده می‌شود
    return _buildImageWithoutColor(validUrl);
  }

  // ✅ ویجت نمایش عکس بدون تغییر رنگ
  Widget _buildImageWithoutColor(String url) {
    return Image.network(
      url,
      width: widget.width,
      height: widget.height,
      fit: widget.fit ?? BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildLoadingWidget();
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint("❌ IMAGE ERROR: $error");
        debugPrint("❌ URL: $url");

        // ✅ نمایش خطا با جزئیات بیشتر
        return Container(
          width: widget.width,
          height: widget.height,
          color: Colors.red.withOpacity(0.1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, color: Colors.red, size: 40),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'خطا در بارگذاری تصویر',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: Text(
                  error.toString().replaceFirst('Exception: ', ''),
                  style: TextStyle(color: Colors.red, fontSize: 8),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ✅ ویجت نمایش عکس با قابلیت تغییر رنگ
  Widget _buildImageWithColor(String url) {
    return ValueListenableBuilder(
      valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, themeMode, child) {
        final themeColor = _getThemeColor(themeMode);

        return ColorFiltered(
          colorFilter: ColorFilter.mode(
            themeColor ?? Colors.transparent,
            BlendMode.srcIn,
          ),
          child: Image.network(
            url,
            width: widget.width,
            height: widget.height,
            fit: widget.fit ?? BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildLoadingWidget();
            },
            errorBuilder: (context, error, stackTrace) {
              debugPrint("❌ COLORED IMAGE ERROR: $error");
              debugPrint("❌ URL: $url");
              return Container(
                width: widget.width,
                height: widget.height,
                color: Colors.grey.withOpacity(0.2),
                child: Icon(Icons.broken_image, color: Colors.grey),
              );
            },
          ),
        );
      },
    );
  }

  // ✅ متد محاسبه رنگ بر اساس تم
  Color? _getThemeColor(AdaptiveThemeMode themeMode) {
    // اگر changeColorByTheme فعال نباشد، رنگ اصلی را برمی‌گردانیم
    if (widget.changeColorByTheme != true) {
      return widget.color;
    }

    final isDark = themeMode == AdaptiveThemeMode.dark;

    if (isDark) {
      return widget.darkModeColor ?? Colors.white;
    } else {
      return widget.lightModeColor ?? Colors.black;
    }
  }

  // ✅ ویجت لودینگ
  Widget _buildLoadingWidget() {
    return Container(
      width: widget.width ?? 340,
      height: widget.height ?? 280,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: Colors.grey,
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:adaptive_theme/adaptive_theme.dart';
//
// class ImageLoader extends StatefulWidget {
//   final String? url;
//   final bool useLoading;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final Color? color;
//
//   // ✅ پارامتر برای کنترل تغییر رنگ بر اساس تم
//   final bool? changeColorByTheme;
//   final Color? lightModeColor;
//   final Color? darkModeColor;
//
//   const ImageLoader(
//       this.url, {
//         super.key,
//         this.useLoading = true,
//         this.width,
//         this.height,
//         this.fit,
//         this.color,
//         this.changeColorByTheme = false,
//         this.lightModeColor,
//         this.darkModeColor,
//       });
//
//   @override
//   State<ImageLoader> createState() => _ImageLoaderState();
// }
//
// class _ImageLoaderState extends State<ImageLoader> {
//   @override
//   Widget build(BuildContext context) {
//     // ✅ اگر URL null یا خالی باشد، هیچ چیزی نمایش نده
//     if (widget.url == null || widget.url!.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     // اگر changeColorByTheme فعال باشد، عکس با تغییر رنگ نمایش داده می‌شود
//     if (widget.changeColorByTheme == true) {
//       return _buildImageWithColor();
//     }
//
//     // در غیر این صورت عکس بدون تغییر رنگ نمایش داده می‌شود
//     return _buildImageWithoutColor();
//   }
//
//   // ✅ ویجت نمایش عکس بدون تغییر رنگ
//   Widget _buildImageWithoutColor() {
//     debugPrint("IMAGE URL: ${widget.url}");
//     return Image.network(
//       widget.url!,
//       width: widget.width,
//       height: widget.height,
//       fit: widget.fit ?? BoxFit.cover,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return _buildLoadingWidget();
//       },
//       errorBuilder: (context, error, stackTrace) {
//         debugPrint("IMAGE ERROR: $error");
//         return Container(
//           width: widget.width,
//           height: widget.height,
//           color: Colors.red.withOpacity(.2),
//           child: const Icon(Icons.broken_image),
//         );
//       },
//     );
//   }
//
//   // ✅ ویجت نمایش عکس با قابلیت تغییر رنگ
//   Widget _buildImageWithColor() {
//     return ValueListenableBuilder(
//       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, themeMode, child) {
//         final themeColor = _getThemeColor(themeMode);
//
//         return ColorFiltered(
//           colorFilter: ColorFilter.mode(
//             themeColor ?? Colors.transparent,
//             BlendMode.srcIn,
//           ),
//           child: Image.network(
//             widget.url!,
//             width: widget.width,
//             height: widget.height,
//             fit: widget.fit ?? BoxFit.cover,
//             loadingBuilder: (context, child, loadingProgress) {
//               if (loadingProgress == null) return child;
//               return _buildLoadingWidget();
//             },
//             errorBuilder: (context, error, stackTrace) {
//               return const SizedBox.shrink();
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   // ✅ متد محاسبه رنگ بر اساس تم
//   Color? _getThemeColor(AdaptiveThemeMode themeMode) {
//     // اگر changeColorByTheme فعال نباشد، رنگ اصلی را برمی‌گردانیم
//     if (widget.changeColorByTheme != true) {
//       return widget.color;
//     }
//
//     final isDark = themeMode == AdaptiveThemeMode.dark;
//
//     if (isDark) {
//       return widget.darkModeColor ?? Colors.white;
//     } else {
//       return widget.lightModeColor ?? Colors.black;
//     }
//   }
//
//   // ✅ ویجت لودینگ
//   Widget _buildLoadingWidget() {
//     return Container(
//       width: widget.width ?? 340,
//       height: widget.height ?? 280,
//       decoration: BoxDecoration(
//         color: Colors.grey.shade200,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: const Center(
//         child: CircularProgressIndicator(
//           color: Colors.grey,
//         ),
//       ),
//     );
//   }
// }
// // class ImageLoader extends StatefulWidget {
// //   final String? url;
// //   final double? width;
// //   final double? height;
// //   final BoxFit? fit;
// //   final Color? color;
// //
// //   // ✅ پارامتر برای کنترل تغییر رنگ بر اساس تم
// //   final bool? changeColorByTheme;
// //   final Color? lightModeColor;
// //   final Color? darkModeColor;
// //
// //   const ImageLoader(
// //       this.url, {
// //         super.key,
// //         this.width,
// //         this.height,
// //         this.fit,
// //         this.color,
// //         this.changeColorByTheme = false,
// //         this.lightModeColor,
// //         this.darkModeColor,
// //       });
// //
// //   @override
// //   State<ImageLoader> createState() => _ImageLoaderState();
// // }
// //
// // class _ImageLoaderState extends State<ImageLoader> {
// //   bool _hasError = false;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _checkUrl();
// //   }
// //
// //   @override
// //   void didUpdateWidget(ImageLoader oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (oldWidget.url != widget.url) {
// //       _checkUrl();
// //     }
// //   }
// //
// //   void _checkUrl() {
// //     // اگر URL null یا خالی باشد
// //     if (widget.url == null || widget.url!.isEmpty) {
// //       setState(() {
// //         _hasError = true;
// //       });
// //     } else {
// //       setState(() {
// //         _hasError = false;
// //       });
// //     }
// //   }
// //
// //   // ✅ متد محاسبه رنگ بر اساس تم
// //   Color? _getThemeColor(AdaptiveThemeMode themeMode) {
// //     // اگر changeColorByTheme فعال نباشد، رنگ اصلی را برمی‌گردانیم
// //     if (widget.changeColorByTheme != true) {
// //       return widget.color;
// //     }
// //
// //     final isDark = themeMode == AdaptiveThemeMode.dark;
// //
// //     if (isDark) {
// //       return widget.darkModeColor ?? Colors.white;
// //     } else {
// //       return widget.lightModeColor ?? Colors.black;
// //     }
// //   }
// //
// //   // ✅ ویجت نمایش عکس بدون تغییر رنگ
// //   Widget _buildImageWithoutColor() {
// //     return Image.network(
// //       widget.url!,
// //       width: widget.width,
// //       height: widget.height,
// //       fit: widget.fit ?? BoxFit.cover,
// //       errorBuilder: (context, error, stackTrace) {
// //         return const SizedBox.shrink();
// //       },
// //     );
// //   }
// //
// //   // ✅ ویجت نمایش عکس با قابلیت تغییر رنگ
// //   Widget _buildImageWithColor() {
// //     return ValueListenableBuilder(
// //       valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
// //       builder: (context, themeMode, child) {
// //         final themeColor = _getThemeColor(themeMode);
// //
// //         return ColorFiltered(
// //           colorFilter: ColorFilter.mode(
// //             themeColor ?? Colors.transparent,
// //             BlendMode.srcIn,
// //           ),
// //           child: Image.network(
// //             widget.url!,
// //             width: widget.width,
// //             height: widget.height,
// //             fit: widget.fit ?? BoxFit.cover,
// //             errorBuilder: (context, error, stackTrace) {
// //               return const SizedBox.shrink();
// //             },
// //           ),
// //         );
// //       },
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     // ✅ اگر URL null یا خالی باشد یا خطا داشته باشد، هیچ چیزی نمایش نده
// //     if (widget.url == null || widget.url!.isEmpty || _hasError) {
// //       return const SizedBox.shrink();
// //     }
// //
// //     // اگر changeColorByTheme فعال باشد، عکس با تغییر رنگ نمایش داده می‌شود
// //     if (widget.changeColorByTheme == true) {
// //       return _buildImageWithColor();
// //     }
// //
// //     // در غیر این صورت عکس بدون تغییر رنگ نمایش داده می‌شود
// //     return _buildImageWithoutColor();
// //   }
// // }