import 'package:flutter/material.dart';
import 'package:link_mita/core/presentation/extensions/responsive_extension.dart';
import '../../../../core/presentation/constant/size_constant.dart';


class HomeBackground extends StatelessWidget {
  final bool isGrey;
  final Widget child;

  const HomeBackground({
    super.key,
    required this.child,
    this.isGrey = false,
  });

  @override
  Widget build(BuildContext context) {
    var colorScheme = Theme.of(context).colorScheme;
    var color = isGrey
        ? colorScheme.surfaceTint.withOpacity(0.04)
        : colorScheme.background;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: context.isDisplayLargeThanTablet ? 90 : 32,
        horizontal: 32,
      ),
      color: color,
      child: ConstrainedBox(
        // جایگزین MaxWidthBox
        constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
        child: child,
      ),
    );
  }
}
// class HomeBackground extends StatelessWidget {
//   final bool isGrey;
//   final Widget child;
//
//   const HomeBackground({
//     super.key,
//     required this.child,
//     this.isGrey = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     var colorScheme = Theme.of(context).colorScheme;
//     var color = isGrey
//         ? colorScheme.surfaceTint.withOpacity(0.04)
//         : colorScheme.background;
//
//     return Container(
//       padding: EdgeInsets.symmetric(
//         vertical: context.isDisplayLargeThanTablet ? 90 : 32,
//         horizontal: 32,
//       ),
//       color: color,
//       child: MaxWidthBox(
//         maxWidth: MaxSizeConstant.maxWidth,
//         child: child,
//       ),
//     );
//   }
// }
