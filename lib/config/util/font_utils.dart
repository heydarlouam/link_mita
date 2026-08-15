import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:link_mita/config/theme/theme.dart';

// TODO: مسیر فایل تم خودت را بگذار
// مثال: import 'package:link_mita/core/presentation/theme/app_theme.dart';

class FontUtils {
  FontUtils._();

  /// دقیقاً همان familyهای pubspec
  static const Set<String> available = {
    'mh',
    'vazir',
    'dm',
  };

  static const String fallback = 'mh';

  /// از ["vazir"] اولین فونت معتبر را برمی‌گرداند
  static String fromProfile(List<String>? fonts) {
    if (fonts == null || fonts.isEmpty) return fallback;

    final name = fonts.first.trim().toLowerCase();
    return available.contains(name) ? name : fallback;
  }

  /// تم light/dark را با فونت پروفایل آپدیت می‌کند
  static void apply(BuildContext context, List<String>? fonts) {
    final fontFamily = fromProfile(fonts);

    AdaptiveTheme.of(context).setTheme(
      light: buildThemeData(
        context: context,
        fontFamily: fontFamily,
      ),
      dark: buildThemeData(
        context: context,
        isDarkTheme: true,
        fontFamily: fontFamily,
      ),
    );
  }
}