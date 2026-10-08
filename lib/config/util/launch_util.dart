import 'package:deeplink_x/deeplink_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:link_mita/core/data/util/map_link_parser.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_bloc.dart';
import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_event.dart';
import 'package:open_file/open_file.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;

class LaunchUtil {

  static Future<void> launchMap(
      BuildContext context,
      String? url,
      String linkId,
      ) async {
    if (url == null || url.isEmpty) return;

    try {
      final coords = parseMapLink(url);
      if (coords == null) {
        await launchWebWithVisit(context, url, linkId);
        return;
      }

      // ثبت بازدید
      try {
        final visitBloc = context.read<VisitBloc>();
        visitBloc.add(IncreaseVisitEvent(linkId: linkId, linkUrl: url));
      } catch (_) {}

      final deeplinkX = DeeplinkX();
      final destination = Coordinate(
        latitude: coords.lat,
        longitude: coords.lng,
      );

      await deeplinkX.launchMapDirectionsWithCoordsAction(
        actions: [
          GoogleMaps.directionsWithCoords(destination: destination),
          Waze.directionsWithCoords(destination: destination),
          Neshan.directionsWithCoords(destination: destination),
          AppleMaps.directionsWithCoords(destination: destination),
        ],
      );
    } catch (e) {
      debugPrint('❌ launchMap error: $e');
      // 👈 fallback رو برداشتم — چون deeplink_x خودش fallback داره
    }
  }
  static Future<void> launchWeb(String? url, String id) async {
    if (url == null || url.isEmpty) return;

    try {
      // پاک کردن mailto: اگر وجود داشته باشد
      String cleanUrl = url.replaceFirst('mailto:', '').trim();

      // تشخیص ایمیل
      if (isEmail(cleanUrl)) {
        debugPrint('📧 Email detected: $cleanUrl');
        await launchEmailApp(cleanUrl, id);
        return;
      }

      // اگر ایمیل نبود، وب باز کن
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        debugPrint('🚀 Launching web with ID: $id');
        await launchUrl(uri, webOnlyWindowName: '_blank');
      }
    } catch (e) {
      debugPrint('Error launching web: $e');
    }
  }

  static bool isEmail(String input) {
    // پشتیبانی از همه دامنه‌های ایمیل
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(input);
  }

  static Future<void> launchEmailApp(String? email, String id) async {
    if (email == null || email.isEmpty) return;

    try {
      // تشخیص سرویس ایمیل برای باز کردن اپ خاص
      String emailLower = email.toLowerCase();

      String? customScheme;
      if (emailLower.contains('@gmail.com')) {
        customScheme = 'googlegmail://co?to=$email'; // جیمیل
      } else if (emailLower.contains('@outlook.com') || emailLower.contains('@hotmail.com')) {
        customScheme = 'ms-outlook://compose?to=$email'; // اوت‌لوک
      } else if (emailLower.contains('@yahoo.com')) {
        customScheme = 'ymail://mail/compose?to=$email'; // یاهو
      }

      // اگر سرویس خاص شناسایی شد، ابتدا اپ مخصوص را امتحان کن
      if (customScheme != null) {
        try {
          final customUri = Uri.parse(customScheme);
          if (await canLaunchUrl(customUri)) {
            debugPrint('📧 Opening specific email app for: $email');
            await launchUrl(customUri);
            return;
          }
        } catch (e) {
          debugPrint('⚠️ Custom email app not available, falling back to mailto');
        }
      }

      // Fallback به mailto عمومی
      final mailtoUri = Uri.parse('mailto:$email');
      if (await canLaunchUrl(mailtoUri)) {
        debugPrint('📧 Opening default email app for: $email (ID: $id)');
        await launchUrl(mailtoUri);
      } else {
        debugPrint('❌ No email app found');
        // در صورت نبود اپ ایمیل، می‌توانید پیام دهید
      }
    } catch (e) {
      debugPrint('Error launching email: $e');
    }
  }
  // متد جدید با پشتیبانی از بازدید (بیصدا)
  static Future<void> launchWebWithVisit(
      BuildContext context,
      String? url,
      String linkId,
      ) async {
    if (url == null || url.isEmpty) return;

    try {
      final visitBloc = context.read<VisitBloc>();

      // اضافه کردن رویداد افزایش بازدید (کاربر چیزی نمی‌بینه)
      visitBloc.add(IncreaseVisitEvent(
        linkId: linkId,
        linkUrl: url,
      ));
    } catch (e) {
      // اگر Bloc در دسترس نبود، فقط لینک را باز کن
      await launchWeb(url, linkId);
      debugPrint('VisitBloc not available: $e');
    }
  }

  static Future<void> launchWebMe(String? url) async {
    if (url == null || url.isEmpty) return;

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        debugPrint('inam hast');
        await launchUrl(uri, webOnlyWindowName: '_blank');
      }
    } catch (e) {
      debugPrint('Error launching web: $e');
    }
  }

  static Future<void> launchEmail(String? email) async {
    if (email == null || email.isEmpty) return;

    try {
      final uri = Uri.parse('mailto:$email');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Error launching email: $e');
    }
  }

  static Future<void> launchPhone(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return;

    try {
      final uri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Error launching phone: $e');
    }
  }

  static Future<void> launchSms(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return;

    try {
      final uri = Uri(scheme: 'sms', path: phoneNumber);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Error launching SMS: $e');
    }
  }

  static void copyToClipboard(BuildContext context, String? text, String label) {
    if (text == null || text.isEmpty) return;

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label کپی شد!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  static Future<void> shareContact(BuildContext context, String vcfContent, String fileName) async {
    try {
      if (kIsWeb) {
        // ===== وب =====
        final bytes = utf8.encode(vcfContent);
        final blob = html.Blob([bytes], 'text/vcard;charset=utf-8');
        final url = html.Url.createObjectUrlFromBlob(blob);

        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', fileName)
          ..style.display = 'none';
        html.document.body!.append(anchor);
        anchor.click();

        html.Url.revokeObjectUrl(url);
        anchor.remove();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ فایل vcf دانلود شد'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        // ===== موبایل و دسکتاپ =====
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(vcfContent);

        // اندروید: سعی کن با OpenFile باز کنی
        if (Platform.isAndroid) {
          try {
            final result = await OpenFile.open(
              file.path,
              type: 'text/vcard',
            );

            if (result.type != ResultType.done && context.mounted) {
              await Share.shareXFiles(
                [XFile(file.path, mimeType: 'text/vcard')],
                text: 'ذخیره تماس',
              );
            }

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ مخاطب ذخیره شد'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          } catch (e) {
            // اگر OpenFile کار نکرد، از Share استفاده کن
            await Share.shareXFiles(
              [XFile(file.path, mimeType: 'text/vcard')],
              text: 'ذخیره تماس',
            );

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          }
        } else {
          // iOS و سایر پلتفرم‌ها
          await Share.shareXFiles(
            [XFile(file.path, mimeType: 'text/vcard')],
            text: 'ذخیره تماس',
          );

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطا: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      debugPrint('Error sharing contact: $e');
    }
  }
}