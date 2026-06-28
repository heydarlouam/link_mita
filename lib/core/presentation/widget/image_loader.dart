import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:lottie/lottie.dart';




import 'package:dio/dio.dart';


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:dio/dio.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:dio/dio.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

class ImageLoader extends StatefulWidget {
  final String url;
  final bool useLoading;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Color? color;
  final String? apiKey;
  final String? projectId;

  // ✅ پارامتر جدید برای کنترل تغییر رنگ بر اساس تم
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
        this.apiKey,
        this.projectId,
        this.changeColorByTheme = false,
        this.lightModeColor,
        this.darkModeColor,
      });

  @override
  State<ImageLoader> createState() => _ImageLoaderState();
}

class _ImageLoaderState extends State<ImageLoader> {
  bool _isLoading = true;
  bool _hasError = false;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _prepareImage();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ اینجا می‌توانیم به تغییرات تم گوش دهیم
    // اما برای به‌روزرسانی خودکار از ValueListenableBuilder استفاده می‌کنیم
  }

  Future<void> _prepareImage() async {
    if (widget.apiKey != null && widget.projectId != null) {
      try {
        final dio = Dio();
        final response = await dio.get(
          widget.url,
          options: Options(
            headers: {
              'X-Appwrite-Project': widget.projectId,
              'X-Appwrite-Key': widget.apiKey,
            },
            responseType: ResponseType.bytes,
          ),
        );

        if (response.statusCode == 200) {
          final base64Image = base64Encode(response.data);
          setState(() {
            _imageUrl = 'data:image/png;base64,$base64Image';
            _isLoading = false;
          });
        } else {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _imageUrl = widget.url;
        _isLoading = false;
      });
    }
  }

  // ✅ متد محاسبه رنگ بر اساس تم
  Color? _getThemeColor(AdaptiveThemeMode themeMode) {
    if (!widget.changeColorByTheme!) return widget.color;

    final isDark = themeMode == AdaptiveThemeMode.dark;

    if (isDark) {
      return widget.darkModeColor ?? Colors.white;
    } else {
      return widget.lightModeColor ?? Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        width: widget.width ?? 340,
        height: widget.height ?? 280,
        color: Colors.transparent,
        child: Center(
          child: Lottie.asset(
            'assets/lottie/clock.json',
            width: widget.width ?? 340,
            height: widget.height ?? 280,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    if (_hasError || _imageUrl == null) {
      return Container(
        width: widget.width ?? 340,
        height: widget.height ?? 280,
        color: Colors.transparent,
        child: Center(
          child: Lottie.asset(
            'assets/lottie/nofile.json',
            width: widget.width ?? 340,
            height: widget.height ?? 280,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // ✅ استفاده از ValueListenableBuilder برای واکنش به تغییرات تم
    return ValueListenableBuilder(
      valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, themeMode, child) {
        final themeColor = _getThemeColor(themeMode);

        return Image.network(
          _imageUrl!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit ?? BoxFit.cover,
          color: themeColor,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: Lottie.asset(
                'assets/lottie/clock.json',
                width: widget.width ?? 340,
                height: widget.height ?? 280,
                fit: BoxFit.cover,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: widget.width ?? 340,
              height: widget.height ?? 280,
              color: Colors.transparent,
              child: Center(
                child: Lottie.asset(
                  'assets/lottie/nofile.json',
                  width: widget.width ?? 340,
                  height: widget.height ?? 280,
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
//
// class ImageLoader extends StatefulWidget {
//   final String url;
//   final bool useLoading;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final Color? color;
//   final String? apiKey;      // ✅ API Key برای احراز هویت
//   final String? projectId;   // ✅ Project ID
//
//   const ImageLoader(
//       this.url, {
//         super.key,
//         this.useLoading = true,
//         this.width,
//         this.height,
//         this.fit,
//         this.color,
//         this.apiKey,
//         this.projectId,
//       });
//
//   @override
//   State<ImageLoader> createState() => _ImageLoaderState();
// }
//
// class _ImageLoaderState extends State<ImageLoader> {
//   bool _isLoading = true;
//   bool _hasError = false;
//   String? _imageUrl;
//
//   @override
//   void initState() {
//     super.initState();
//     _prepareImage();
//   }
//
//   Future<void> _prepareImage() async {
//     // اگر API Key وجود داشت، URL رو با Headers آماده کن
//     if (widget.apiKey != null && widget.projectId != null) {
//       try {
//         final dio = Dio();
//         final response = await dio.get(
//           widget.url,
//           options: Options(
//             headers: {
//               'X-Appwrite-Project': widget.projectId,
//               'X-Appwrite-Key': widget.apiKey,
//             },
//             responseType: ResponseType.bytes,
//           ),
//         );
//
//         if (response.statusCode == 200) {
//           // تبدیل به Base64 برای نمایش
//           final base64Image = base64Encode(response.data);
//           setState(() {
//             _imageUrl = 'data:image/png;base64,$base64Image';
//             _isLoading = false;
//           });
//         } else {
//           setState(() {
//             _hasError = true;
//             _isLoading = false;
//           });
//         }
//       } catch (e) {
//         setState(() {
//           _hasError = true;
//           _isLoading = false;
//         });
//       }
//     } else {
//       // بدون API Key
//       setState(() {
//         _imageUrl = widget.url;
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return Container(
//         width: widget.width ?? 340,
//         height: widget.height ?? 280,
//         color: Colors.transparent,
//         child: Center(
//           child: Lottie.asset(
//             'assets/lottie/clock.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         ),
//       );
//     }
//
//     if (_hasError || _imageUrl == null) {
//       return Container(
//         width: widget.width ?? 340,
//         height: widget.height ?? 280,
//         color: Colors.transparent,
//         child: Center(
//           child: Lottie.asset(
//             'assets/lottie/nofile.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         ),
//       );
//     }
//
//     return Image.network(
//       _imageUrl!,
//       width: widget.width,
//       height: widget.height,
//       fit: widget.fit ?? BoxFit.cover,
//       color: widget.color,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Center(
//           child: Lottie.asset(
//             'assets/lottie/clock.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Container(
//           width: widget.width ?? 340,
//           height: widget.height ?? 280,
//           color: Colors.transparent,
//           child: Center(
//             child: Lottie.asset(
//               'assets/lottie/nofile.json',
//               width: widget.width ?? 340,
//               height: widget.height ?? 280,
//               fit: BoxFit.cover,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


// class ImageLoader extends StatefulWidget {
//   final String url;
//   final bool useLoading;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final Color? color;
//
//   const ImageLoader(
//       this.url, {
//         super.key,
//         this.useLoading = true,
//         this.width,
//         this.height,
//         this.fit,
//         this.color,
//       });
//
//   @override
//   State<ImageLoader> createState() => _ImageLoaderState();
// }
//
// class _ImageLoaderState extends State<ImageLoader> {
//   bool _isPng = false;
//   bool _isLoading = true;
//   bool _showImage = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _checkFormat();
//   }
//
//   Future<void> _checkFormat() async {
//     try {
//       final response = await http.head(Uri.parse(widget.url));
//       final contentType = response.headers['content-type'] ?? '';
//
//       // ✅ فقط اگر ویجت still mounted باشه
//       if (mounted) {
//         setState(() {
//           _isPng = contentType.contains('png');
//           _isLoading = false;
//         });
//       }
//
//       await Future.delayed(const Duration(seconds: 5));
//
//       if (mounted) {
//         setState(() {
//           _showImage = true;
//         });
//       }
//     } catch (e) {
//       // ✅ فقط اگر ویجت still mounted باشه
//       if (mounted) {
//         setState(() {
//           _isPng = false;
//           _isLoading = false;
//         });
//       }
//
//       await Future.delayed(const Duration(seconds: 3));
//
//       if (mounted) {
//         setState(() {
//           _showImage = true;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // اگر در حال لودینگ هستیم یا هنوز ۵ ثانیه نشده
//     if (_isLoading || !_showImage) {
//       return Container(
//         width: widget.width ?? 340,
//         height: widget.height ?? 280,
//         color: Colors.transparent,
//         child: Center(
//           child: Lottie.asset(
//             'assets/lottie/clock.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         ),
//       );
//     }
//
//     final shouldApplyColor = _isPng && widget.color != null;
//
//     Widget imageWidget = Image.network(
//       widget.url,
//       width: widget.width,
//       height: widget.height,
//       fit: widget.fit ?? BoxFit.cover,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Center(
//           child: Lottie.asset(
//             'assets/lottie/clock.json',
//             width: widget.width ?? 340,
//             height: widget.height ?? 280,
//             fit: BoxFit.cover,
//           ),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         print(error);
//         print(stackTrace
//         );
//         return Container(
//           width: widget.width ?? 340,
//           height: widget.height ?? 280,
//           color: Colors.transparent,
//           child: Center(
//             child: Lottie.asset(
//               'assets/lottie/nofile.json',
//               width: widget.width ?? 340,
//               height: widget.height ?? 280,
//               fit: BoxFit.cover,
//             ),
//           ),
//         );
//       },
//     );
//
//     if (shouldApplyColor) {
//       imageWidget = ColorFiltered(
//         colorFilter: ColorFilter.mode(
//           widget.color!,
//           BlendMode.srcATop,
//         ),
//         child: imageWidget,
//       );
//     }
//
//     return imageWidget;
//   }
// }