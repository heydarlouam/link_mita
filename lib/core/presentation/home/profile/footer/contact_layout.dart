


import 'package:flutter/material.dart';
import 'package:link_mita/config/theme/theme_picture.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
import 'package:link_mita/core/presentation/home/profile/widget_global/home_background.dart';
import 'package:link_mita/config/util/launch_util.dart';

// class ContactLayout extends StatelessWidget {
//   final bool isGrey;
//
//   const ContactLayout({super.key, this.isGrey = false});
//
//   @override
//   Widget build(BuildContext context) {
//     return HomeBackground(
//       isGrey: isGrey,
//       child: Column(
//         children: [
//           GapConstant.h48,
//           SizedBox(
//             width: 700,
//             child: const Text(
//               'من برنامه‌نویس این پروژه هستم. اگر شما هم می‌خواهید یک پروفایل اختصاصی داشته باشید، از طریق ایمیل زیر با من در ارتباط باشید',
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 15),
//             ),
//           ),
//           GapConstant.h48,
//           _emailLayout(context),
//         ],
//       ),
//     );
//   }
//
//   Widget _emailLayout(BuildContext context) {
//     const String email = 'tmlinks.ir@gmail.com';
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         GapConstant.h20,
//         GestureDetector(
//           onTap: () => LaunchUtil.launchEmail(email),
//           child: const ThemedLottie(
//             assetPath: 'assets/lottie/Inbox_phone_sync.json',
//             width: 40,
//             height: 40,
//           ),
//         ),
//
//         if (context.isDisplayLargeThanTablet)
//           GapConstant.w8
//         else
//           GapConstant.w4,
//         GestureDetector(
//           onTap: () => LaunchUtil.launchEmail(email),
//           child: Text(
//             email,
//             style: context.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
//             textScaleFactor: context.titleScaleFactor,
//           ),
//         ),
//
//         GapConstant.h20,
//       ],
//     );
//   }
// }

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
// importهای LaunchUtil و ThemedLottie خودت را نگه دار

class ContactLayout extends StatelessWidget {
  final bool isGrey;

  const ContactLayout({super.key, this.isGrey = false});

  static const String _bgAsset = 'assets/image/wow.png';
  static const String _email = 'tmlinks.ir@gmail.com';

  @override
  Widget build(BuildContext context) {
    return HomeBackground(
      isGrey: isGrey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            width: double.infinity,
            height: context.isDisplayLargeThanTablet ? 500 : 420,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ===== بک‌گراند عکس =====
                Image.asset(
                  _bgAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),

                // لایه تیره ملایم برای خوانایی
                Container(
                  color: Colors.black.withOpacity(0.35),
                ),

                // ===== کارت بلر وسط =====
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 490),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 28,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 24,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'من برنامه‌نویس این پروژه هستم. اگر شما هم می‌خواهید یک پروفایل اختصاصی داشته باشید، از طریق ایمیل زیر با من در ارتباط باشید',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15,
                                    height: 1.7,
                                    color: Colors.white.withOpacity(0.95),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                GapConstant.h24,
                                _emailLayout(context),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailLayout(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => LaunchUtil.launchEmail(_email),
          child: const ThemedLottie(
            assetPath: 'assets/lottie/Inbox_phone_sync.json',
            width: 40,
            height: 40,
          ),
        ),
        GapConstant.h12,
        GestureDetector(
          onTap: () => LaunchUtil.launchEmail(_email),
          child: Text(
            _email,
            textAlign: TextAlign.center,
            style: (context.headlineSmall ?? const TextStyle(fontSize: 22)).copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
            textScaleFactor: context.titleScaleFactor,
          ),
        ),
      ],
    );
  }
}