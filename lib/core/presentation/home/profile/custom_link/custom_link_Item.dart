



import 'package:flutter/material.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/config/util/launch_util.dart';



class CustomLinksSection extends StatelessWidget {
  final List<ProfileLinkModel> items;
  final bool isGrey;

  const CustomLinksSection({required this.items, this.isGrey = false});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          const ChipWidget(text: 'لینک‌های سفارشی'),
          GapConstant.h56,
          _listCustomLinks(context),
        ],
      ),
    );
  }

  Widget _listCustomLinks(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 24,
      spacing: 24,
      children: items.map((link) => CustomLinkItem(link: link)).toList(),
    );
  }
}

class CustomLinkItem extends StatelessWidget {
  final ProfileLinkModel link;

  const CustomLinkItem({required this.link});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final nameFa = link.name_fa ?? '';
    final id = link.$id ?? '';
    final iconUrl = link.icon_url ?? '';
    final linkUrl = link.link_url ?? '';

    String displayText = nameFa;
    if (displayText.length > 100) {
      displayText = displayText.substring(0, 100);
    }

    return InkWell(

      onTap: () {
        if (linkUrl.isNotEmpty && id.isNotEmpty) {
          LaunchUtil.launchWebWithVisit(context, linkUrl, id);
        } else if (linkUrl.isNotEmpty) {
          LaunchUtil.launchWeb(linkUrl, id);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390, minHeight: 100),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onInverseSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
              width: 0.4,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 4),
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (displayText.isNotEmpty)
                Flexible(
                  child: Text(
                    displayText,
                    style: context.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textScaleFactor: context.titleScaleFactor,
                    maxLines: 10,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.end,
                  ),
                ),
              if (displayText.isNotEmpty) GapConstant.w16,
              if (iconUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    iconUrl,
                    width: 90,
                    height: 90,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 90,
                        height: 90,
                        color: Colors.grey.shade300,
                        child: const Icon(
                          Icons.link,
                          size: 24,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}