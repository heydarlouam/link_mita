import 'package:flutter/material.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/image_loader.dart';

class CertificatesSection extends StatelessWidget {
  final List<CertificateModel> certificates;
  final bool isGrey;

  const CertificatesSection({
    super.key,
    required this.certificates,
    this.isGrey = false,
  });

  @override
  Widget build(BuildContext context) {
    if (certificates.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          const ChipWidget(text: 'مجوزها'),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 32,
            spacing: context.isDisplayLargeThanTablet ? 64 : 32,
            children: certificates
                .map((cert) => _CertificateItem(certificate: cert))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _CertificateItem extends StatelessWidget {
  final CertificateModel certificate;

  const _CertificateItem({required this.certificate});

  @override
  Widget build(BuildContext context) {
    const double tabletSize = 120;
    const double phoneSize = 105;
    final isDark = context.isDarkMode;

    final imageUrl = certificate.image_url ?? '';
    final nameFa = certificate.name_fa ?? '';
    final linkUrl = certificate.link_url ?? '';

    final size = context.isDisplayLargeThanTablet ? tabletSize : phoneSize;

    return GestureDetector(
      onTap: linkUrl.isNotEmpty
          ? () => LaunchUtil.launchWeb(linkUrl, certificate.id ?? '')
          : null,
      child: Column(
        children: [
          if (imageUrl.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ImageLoader(
                  imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          if (imageUrl.isNotEmpty && nameFa.isNotEmpty) GapConstant.h16,
          if (nameFa.isNotEmpty)
            SizedBox(
              width: size + 10,
              child: Text(
                nameFa,
                style: context.bodyMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}