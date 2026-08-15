



import 'package:flutter/material.dart';
import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
import 'package:link_mita/core/presentation/home/extensions/build_context_extension.dart';
import 'package:link_mita/config/util/launch_util.dart';

class ContactActions extends StatelessWidget {
  final String phoneNumber;

  const ContactActions({required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _ContactButton(

          imagePath: 'assets/icons/call_icon.png', // استفاده از مسیر تصویر

          label: 'پیامک',
          onTap: () => LaunchUtil.launchSms(phoneNumber),
          color: Colors.blue,
        ),

        GapConstant.w16,
        _ContactButton(
          imagePath: 'assets/icons/calling_icon.png', // استفاده از مسیر تصویر
          label: 'تماس',
          onTap: () => LaunchUtil.launchPhone(phoneNumber),
          color: Colors.green,
        ),
      ],
    );
  }
}


class _ContactButton extends StatelessWidget {
  final String imagePath; // تغییر از IconData به String
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ContactButton({
    required this.imagePath, // تغییر
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;


    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 87,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(isDark ? 0.3 : 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // استفاده از ColorFiltered برای حساسیت به تم
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                isDark ? Colors.white : Colors.black87,
                BlendMode.srcIn,
              ),
              child: Image.asset(
                imagePath,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            GapConstant.w4,
            Text(
              label,
              style: context.bodyMedium?.copyWith(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
