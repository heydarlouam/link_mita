import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

extension XResponsiveBuildContext on BuildContext {
  bool get isDisplayLargeThanTablet =>
      ResponsiveBreakpoints.of(this).largerThan(TABLET);

  /// 📱 موبایل (عرض ≤ 450)
  bool get isPhone => ResponsiveBreakpoints.of(this).smallerThan(DESKTOP);

  /// 💻 دسکتاپ (عرض > 800)
  bool get isDesktop => ResponsiveBreakpoints.of(this).largerThan(TABLET);

  /// 🖥 مانیتور بزرگ (عرض > 1920)
  bool get isWideScreen => ResponsiveBreakpoints.of(this).largerThan(DESKTOP);
}

extension XResponsiveFontSize on BuildContext {
  double get titleScaleFactor => isDisplayLargeThanTablet ? 1 : 0.8;
}

extension XMediaQuery on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
}