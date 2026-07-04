




import 'package:flutter/material.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/link_items.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';

class LinksAddressSection extends StatelessWidget {
  final String title;
  final List<ProfileLinkModel> items;
  final bool isGrey;

  const LinksAddressSection({
    required this.title,
    required this.items,
    this.isGrey = false,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          ChipWidget(text: title),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 32,
            spacing: context.isDisplayLargeThanTablet ? 64 : 32,
            children: items.map((link) => LinkItem(link: link)).toList(),
          ),
        ],
      ),
    );
  }
}
