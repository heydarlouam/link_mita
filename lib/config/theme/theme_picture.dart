

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ThemedLottie extends StatelessWidget {
  final String assetPath;
  final double width;
  final double height;

  const ThemedLottie({
    required this.assetPath,
    this.width = 60,
    this.height = 60,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, _) {
        final isDark = AdaptiveTheme.of(context).mode.isDark;

        return SizedBox(
          width: width,
          height: height,
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              isDark ? Colors.white : Colors.black,
              BlendMode.srcIn,
            ),
            child: Lottie.asset(assetPath, fit: BoxFit.contain, repeat: true),
          ),
        );
      },
    );
  }
}
