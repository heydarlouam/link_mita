
import 'package:flutter/material.dart';
import 'package:link_mita/config/theme/theme_picture.dart';
import 'package:link_mita/core/data/models/profile_response_model.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/header/action_header.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/config/util/launch_util.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/image_loader.dart';
import 'package:lottie/lottie.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileModel profile;

  const ProfileHeader({required this.profile});
  @override
  Widget build(BuildContext context) {
    final logoUrl = profile.logo_url;
    final hasLogo = logoUrl != null && logoUrl.isNotEmpty;

    return HomeBackground(
      child: ResponsiveRowColumn(
        columnMainAxisAlignment: MainAxisAlignment.center,
        columnSpacing: 32,
        rowMainAxisAlignment: hasLogo
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.center,   // 👈 اگه عکس نیست، وسط‌چین
        layout: context.isDisplayLargeThanTablet
            ? ResponsiveRowColumnType.ROW
            : ResponsiveRowColumnType.COLUMN,
        children: [
          // 👈 فقط اگه عکس هست، این آیتم رو اضافه کن
          if (hasLogo)
            ResponsiveRowColumnItem(
              rowFlex: 4,
              columnOrder: 1,
              child: _rightLayout(context),
            ),
          ResponsiveRowColumnItem(
            rowFlex: 5,
            columnOrder: 2,
            child: _leftLayout(context),
          ),
        ],
      ),
    );
  }
  // @override
  // Widget build(BuildContext context) {
  //   return HomeBackground(
  //     child: ResponsiveRowColumn(
  //       columnMainAxisAlignment: MainAxisAlignment.center,
  //       columnSpacing: 32,
  //       rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       layout: context.isDisplayLargeThanTablet
  //           ? ResponsiveRowColumnType.ROW
  //           : ResponsiveRowColumnType.COLUMN,
  //       children: [
  //         ResponsiveRowColumnItem(
  //           rowFlex: 4,
  //           columnOrder: 1,
  //           child: _rightLayout(context),
  //         ),
  //         ResponsiveRowColumnItem(
  //           rowFlex: 5,
  //           columnOrder: 2,
  //           child: _leftLayout(context),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _rightLayout(BuildContext context) {
    final logoUrl = profile.logo_url;
    final shouldChangeColor = profile.change_logo_color ?? false;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
      ),
      child: ImageLoader(
        logoUrl,
        height: context.isDisplayLargeThanTablet ? 340 : 280,
        width: context.isDisplayLargeThanTablet ? 340 : 280,
        fit: BoxFit.cover,
        changeColorByTheme: shouldChangeColor,
        lightModeColor: Colors.black,
        darkModeColor: Colors.white,
      ),
    );
  }
  // Widget _rightLayout(BuildContext context) {
  //   final logoUrl = profile.logo_url;
  //   final shouldChangeColor = profile.change_logo_color ?? false;
  //
  //   // ✅ اگر logoUrl null باشد، ImageLoader خودش هیچ چیزی نمایش نمی‌دهد
  //   return ConstrainedBox(
  //     constraints: BoxConstraints(
  //       maxHeight: context.isDisplayLargeThanTablet ? 380 : 300,
  //     ),
  //     child: ImageLoader(
  //       logoUrl, // ✅ می‌تواند null باشد
  //       height: context.isDisplayLargeThanTablet ? 340 : 280,
  //       width: context.isDisplayLargeThanTablet ? 340 : 280,
  //       fit: BoxFit.cover,
  //       changeColorByTheme: shouldChangeColor,
  //       lightModeColor: Colors.black,
  //       darkModeColor: Colors.white,
  //     ),
  //   );
  // }

  Widget _leftLayout(BuildContext context) {
    final fullname = profile.fullname ?? '';
    final bio = profile.bio ?? '';
    final phone = profile.phone ?? '';

    final showPhone = (profile.view_phone_number ?? false) && phone.isNotEmpty;
    final showSaveContact = (profile.save_contact ?? false) && phone.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (fullname.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Lottie.asset('assets/lottie/lo_hello.json', width: 70),
              Text(
                fullname,
                style: context.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                textScaleFactor: context.titleScaleFactor,
              ),
            ],
          ),
        if (fullname.isNotEmpty) GapConstant.h16,

        if (bio.isNotEmpty)
          Text(textAlign: TextAlign.end, bio, style: context.bodyMedium),
        if (bio.isNotEmpty) GapConstant.h16,

        if (showPhone) ...[
          Text(
            textAlign: TextAlign.end,
            phone,
            style: context.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          if (phone.isNotEmpty) GapConstant.h16,
          ContactActions(phoneNumber: phone),
          GapConstant.h16,
        ],

        if (showSaveContact) _buttonConnect(context),
      ],
    );
  }

  Widget _buttonConnect(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = context.isDarkMode;

    final buttonColor = colorScheme.surfaceTint.withOpacity(0.04);
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    return SizedBox(
      height: 56,
      width: 190,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: buttonColor,
          foregroundColor: isDark ? Colors.white : Colors.black87,
          overlayColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor, width: 0.5),
          ),
        ),
        onPressed: () => _saveContact(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ThemedLottie(
              assetPath: 'assets/lottie/save_to_contact.json',
              width: 35,
              height: 35,
            ),
            GapConstant.w4,
            Text(
              'ذخیره در مخاطبین',
              style: context.bodyMedium?.copyWith(
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveContact(BuildContext context) async {
    try {
      final fullname = profile.fullname ?? '';
      final phone = profile.phone ?? '';
      final brandName = profile.brand_name ?? '';

      StringBuffer vcf = StringBuffer();
      vcf.writeln('BEGIN:VCARD');
      vcf.writeln('VERSION:3.0');
      vcf.writeln('PRODID:-//Apple Inc.//iPhone OS 15.8.5//EN');
      vcf.writeln('N:;$fullname;;;');
      vcf.writeln('FN:$fullname');

      if (brandName.isNotEmpty) {
        vcf.writeln('ORG:$brandName;');
      }

      if (phone.isNotEmpty) {
        vcf.writeln('TEL;type=CELL;type=VOICE;type=pref:$phone');
      }

      vcf.writeln('END:VCARD');

      final vcfContent = vcf.toString();
      final fileName = "${fullname.replaceAll(' ', '_')}_Contact.vcf";

      await LaunchUtil.shareContact(context, vcfContent, fileName);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطا: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      debugPrint('Error saving contact: $e');
    }
  }
}
