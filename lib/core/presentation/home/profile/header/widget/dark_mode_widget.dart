import 'package:flutter/material.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';

import 'package:fluttericon/typicons_icons.dart';

class DarkModeWidget extends StatefulWidget {
  const DarkModeWidget({super.key});

  @override
  State<DarkModeWidget> createState() => _DarkModeWidgetState();
}

class _DarkModeWidgetState extends State<DarkModeWidget> {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        context.setDarkOrLight();
      },
      icon: Icon(
        !context.isDarkMode
            ? Typicons.sun           // آیکون خورشید (حالت روشن)
            : Typicons.cloud,        // آیکون ابر (حالت تاریک)
      ),
    );
  }
}
// class DarkModeWidget extends StatefulWidget {
//   const DarkModeWidget({super.key});
//
//   @override
//   State<DarkModeWidget> createState() => _DarkModeWidgetState();
// }
//
// class _DarkModeWidgetState extends State<DarkModeWidget> {
//   @override
//   Widget build(BuildContext context) {
//     return IconButton(
//       onPressed: () {
//         context.setDarkOrLight();
//       },
//       icon: Icon(
//         !context.isDarkMode ? Icons.light_mode : Icons.mode_night,
//       ),
//     );
//   }
// }
