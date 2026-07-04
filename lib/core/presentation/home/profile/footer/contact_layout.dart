


import 'package:flutter/material.dart';
import 'package:link_mita/config/theme/theme_picture.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/config/util/launch_util.dart';

class ContactLayout extends StatelessWidget {
  final bool isGrey;

  const ContactLayout({super.key, this.isGrey = false});

  @override
  Widget build(BuildContext context) {
    return HomeBackground(
      isGrey: isGrey,
      child: Column(
        children: [
          GapConstant.h48,
          SizedBox(
            width: 700,
            child: const Text(
              'من برنامه‌نویس این پروژه هستم. اگر شما هم می‌خواهید یک پروفایل اختصاصی داشته باشید، از طریق ایمیل زیر با من در ارتباط باشید',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
          ),
          GapConstant.h48,
          _emailLayout(context),
        ],
      ),
    );
  }

  Widget _emailLayout(BuildContext context) {
    const String email = 'tmlinks.ir@gmail.com';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GapConstant.h20,
        GestureDetector(
          onTap: () => LaunchUtil.launchEmail(email),
          child: const ThemedLottie(
            assetPath: 'assets/lottie/Inbox_phone_sync.json',
            width: 40,
            height: 40,
          ),
        ),

        if (context.isDisplayLargeThanTablet)
          GapConstant.w8
        else
          GapConstant.w4,
        GestureDetector(
          onTap: () => LaunchUtil.launchEmail(email),
          child: Text(
            email,
            style: context.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textScaleFactor: context.titleScaleFactor,
          ),
        ),

        GapConstant.h20,
      ],
    );
  }
}