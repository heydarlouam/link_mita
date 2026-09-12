

import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';


class LinkItem extends StatelessWidget {
  final ProfileLinkModel link;

  const LinkItem({required this.link});

  @override
  Widget build(BuildContext context) {
    const double tabletSize = 84;
    const double phoneSize = 64;
    const double borderRadius = 16;
    final isDark = context.isDarkMode;

    final iconUrl = link.icon_url ?? '';
    final id = link.id ?? '';
    final nameFa = link.name_fa ?? '';
    final linkUrl = link.link_url ?? '';

    return GestureDetector(
      onTap: () {
        if (linkUrl.isEmpty) return;

        // 🆕 اگه آدرس بود، از deeplink_x استفاده کن
        if (link.type == 'address') {
          if (id.isNotEmpty) {
            LaunchUtil.launchMap(context, linkUrl, id);
          } else {
            LaunchUtil.launchMap(context, linkUrl, '');
          }
          return;
        }

        // بقیه لینک‌ها مثل قبل
        if (id.isNotEmpty) {
          LaunchUtil.launchWebWithVisit(context, linkUrl, id);
        } else {
          LaunchUtil.launchWeb(linkUrl, id);
        }
      },
      // onTap: () {
      //   if (linkUrl.isNotEmpty && id.isNotEmpty) {
      //     // فقط لینک باز میشه و بازدید ثبت میشه - کاربر هیچ چیزی نمی‌بینه
      //     LaunchUtil.launchWebWithVisit(context, linkUrl, id);
      //   } else if (linkUrl.isNotEmpty) {
      //     LaunchUtil.launchWeb(linkUrl, id);
      //   }
      // },

      child: Column(
        children: [
          if (iconUrl.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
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
                borderRadius: BorderRadius.circular(borderRadius),
                child: Image.network(
                  iconUrl,
                  width: context.isDisplayLargeThanTablet
                      ? tabletSize
                      : phoneSize,
                  height: context.isDisplayLargeThanTablet
                      ? tabletSize
                      : phoneSize,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: context.isDisplayLargeThanTablet
                          ? tabletSize
                          : phoneSize,
                      height: context.isDisplayLargeThanTablet
                          ? tabletSize
                          : phoneSize,
                      color: Colors.grey.shade300,
                      child: const Icon(
                        Typicons.link,
                        size: 24,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
          if (iconUrl.isNotEmpty) GapConstant.h16,
          if (nameFa.isNotEmpty)
            Text(
              nameFa,
              style: context.bodyMedium,
              textAlign: TextAlign.center,
              textScaleFactor: context.titleScaleFactor,
            ),
        ],
      ),
    );
  }
}