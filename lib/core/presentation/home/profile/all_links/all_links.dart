




import 'package:flutter/material.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/profile/links_address/links_address.dart';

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
    return LinksAddressSection(
      title: 'ارتباط با من',
      items: [...social, ...audio, ...video, ...messenger],
      isGrey: isGrey,
    );
  }
}


