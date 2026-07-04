




import 'package:flutter/material.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/link_items.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';


class AllLinksSection extends StatelessWidget {
  final List<ProfileLinkModel> social;
  final List<ProfileLinkModel> audio;
  final List<ProfileLinkModel> video;
  final List<ProfileLinkModel> messenger;
  final bool isGrey;

  const AllLinksSection({
    required this.social,
    required this.audio,
    required this.video,
    required this.messenger,
    this.isGrey = false,
  });

  @override
  Widget build(BuildContext context) {
    final allLinks = [...social, ...audio, ...video, ...messenger];

    if (allLinks.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          const ChipWidget(text: 'ارتباط با من'),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 32,
            spacing: context.isDisplayLargeThanTablet ? 64 : 32,
            children: allLinks.map((link) => LinkItem(link: link)).toList(),
          ),
        ],
      ),
    );
  }
}


