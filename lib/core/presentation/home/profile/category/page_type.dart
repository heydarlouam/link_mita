




import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/category_bottom_sheet.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/chip_widget.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';

import 'bottom_sheet_appointment/bloc/appointment_bloc.dart';
import 'bottom_sheet_appointment/appointment_bottom_sheet.dart';



class PageTypeSection extends StatelessWidget {
  final List<PageType> pageTypes;
  final bool isGrey;
  final String profileId;

  const PageTypeSection({
    required this.pageTypes,
    this.isGrey = false,
    required this.profileId,
  });

  @override
  Widget build(BuildContext context) {
    if (pageTypes.isEmpty) return const SizedBox.shrink();

    final List<Map<String, dynamic>> typeItems = pageTypes
        .where((type) => type != PageType.empty)
        .map((type) {
      switch (type) {
        case PageType.menu:
          return {'name': 'منو', 'type': 'menu'};
        case PageType.portfolio:
          return {'name': 'نمونه کارها', 'type': 'portfolio'};
        case PageType.reserve:
          return {'name': 'رزرو وقت', 'type': 'reserve'};
        case PageType.empty:
          return null;
      }
    })
        .where((item) => item != null)
        .cast<Map<String, dynamic>>()
        .toList();

    if (typeItems.isEmpty) return const SizedBox.shrink();

    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          const ChipWidget(text: 'دسته‌بندی'),
          GapConstant.h56,
          Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 24,
            spacing: 24,
            children: typeItems
                .map(
                  (item) => PageTypeItem(
                name: item['name']!,
                type: item['type']!,
                profileId: profileId,
              ),
            )
                .toList(),
          ),
        ],
      ),
    );
  }
}


class PageTypeItem extends StatelessWidget {
  final String name;
  final String type;
  final String profileId;

  const PageTypeItem({
    required this.name,
    required this.type,
    required this.profileId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colorScheme = Theme.of(context).colorScheme;

    // ✅ دریافت مسیر آیکون بر اساس نوع
    String getIconPath() {
      if (type == 'reserve') {
        return 'assets/icons/reserve_icons.png';
      } else if (type == 'menu') {
        return 'assets/icons/menu_icon.png';
      } else if (type == 'portfolio') {
        return 'assets/icons/portfolio_icon.png';
      }
      return '';
    }

    // ✅ ویجت آیکون - بدون رنگ پس‌زمینه و بدون حاشیه
    Widget getIconWidget() {
      final String iconPath = getIconPath();

      if (iconPath.isEmpty) {
        return Icon(
          Typicons.th_large,
          size: 40,
          color: isDark ? Colors.white : Colors.black87,
        );
      }

      return ColorFiltered(
        colorFilter: ColorFilter.mode(
          isDark ? Colors.white : Colors.black87,
          BlendMode.srcIn,
        ),
        child: Image.asset(
          iconPath,
          width: 40,
          height: 40,
          fit: BoxFit.contain,
        ),
      );
    }

    return InkWell(
      onTap: () {
        if (type == 'reserve') {
          final bloc = context.read<AppointmentBloc>();

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: Colors.transparent,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: AppointmentBottomSheet(profileId: profileId),
            ),
          );
        } else {
          CategoryBottomSheet.show(context, profileId: profileId, type: type);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 210, minHeight: 90),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.onInverseSurface,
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ آیکون در سمت راست
              getIconWidget(),

              // ✅ فاصله بین آیکون و متن
              const SizedBox(width: 6),

              // ✅ متن در سمت چپ
              Expanded(
                child: Text(
                  name,
                  style: context.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textScaleFactor: context.titleScaleFactor,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}