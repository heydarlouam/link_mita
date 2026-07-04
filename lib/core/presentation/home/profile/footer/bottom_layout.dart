import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/config/util/launch_util.dart';

class BottomLayout extends StatelessWidget {
  const BottomLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      color: Theme.of(context).colorScheme.background,
      child: Center(
        child: MarkdownBody(
          data:
          'Created with ❤️ by [heydarlouam](https://heydarlouam.ir/) ©TmGroup 2026',
          onTapLink: (text, href, title) {
            LaunchUtil.launchWebMe(href);
          },
          styleSheet: MarkdownStyleSheet(
            textAlign: WrapAlignment.center,
            p: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 14,
            ),
            a: TextStyle(
              color: isDark
                  ? Colors.lightBlueAccent
                  : Theme.of(context).primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}