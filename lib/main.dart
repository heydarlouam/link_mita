import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;
import 'package:vcard_vcf/vcard.dart';   // ← import درست

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'پروفایل من',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const ProfilePage(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // اطلاعات خودت رو اینجا تغییر بده
  final String firstName = "علی";
  final String lastName = "احمدی";
  final String phone = "+989123456789";
  final String email = "ali@example.com";
  final String website = "https://example.com";
  final String? organization = "شرکت من";
  final String? jobTitle = "توسعه‌دهنده";
  Future<void> _saveContact(BuildContext context) async {
    final vCard = VCard();

    vCard.firstName = firstName;
    vCard.lastName = lastName;
    vCard.cellPhone = phone;
    vCard.email = email;
    vCard.url = website;
    vCard.organization = organization;
    vCard.jobTitle = jobTitle;

    final vcfContent = vCard.getFormattedString();
    final fileName = "${firstName}_$lastName.vcf";

    if (kIsWeb) {
      // === وب (همون کد قبلی که خوب کار می‌کرد) ===
      final dataUrl = 'data:text/vcard;charset=utf-8,' + Uri.encodeComponent(vcfContent);
      html.window.open(dataUrl, '_self');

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
          const SnackBar(content: Text('✅ فایل vcf آماده دانلود شد')),
        );
      }
    } else {
      // === اندروید / iOS ===
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(vcfContent);

      if (Platform.isAndroid) {
        // مستقیم باز کردن با Contacts (بهترین UX)
        final result = await OpenFile.open(
          file.path,
          type: 'text/vcard',           // خیلی مهمه!
        );

        if (result.type != ResultType.done && context.mounted) {
          // fallback در صورت خطا
          await Share.shareXFiles(
            [XFile(file.path, mimeType: 'text/vcard')],
            text: 'ذخیره تماس $firstName $lastName',
          );
        }
      } else {
        // iOS (share sheet بهتر کار می‌کنه)
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/vcard')],
          text: 'ذخیره تماس $firstName $lastName',
        );
      }
    }
  }
  // Future<void> _saveContact(BuildContext context) async {
  //   final vCard = VCard();
  //
  //   vCard.firstName = firstName;
  //   vCard.lastName = lastName;
  //   vCard.cellPhone = phone;
  //   vCard.email = email;
  //   vCard.url = website;
  //   vCard.organization = organization;
  //   vCard.jobTitle = jobTitle;
  //
  //   final vcfContent = vCard.getFormattedString();
  //   final fileName = "${firstName}_$lastName.vcf";
  //
  //   if (kIsWeb) {
  //     final bytes = utf8.encode(vcfContent);
  //     final blob = html.Blob([bytes], 'text/vcard;charset=utf-8');
  //     final url = html.Url.createObjectUrlFromBlob(blob);
  //
  //     // روش بهبود یافته: استفاده از data URL + window.open برای باز شدن خودکارتر
  //     final dataUrl = 'data:text/vcard;charset=utf-8,' + Uri.encodeComponent(vcfContent);
  //
  //     // اول سعی می‌کنیم مستقیم باز کنیم
  //     html.window.open(dataUrl, '_self');   // یا '_blank'
  //
  //     // fallback به دانلود معمولی
  //     final anchor = html.AnchorElement(href: url)
  //       ..setAttribute('download', fileName)
  //       ..style.display = 'none';
  //     html.document.body!.append(anchor);
  //     anchor.click();
  //
  //     html.Url.revokeObjectUrl(url);
  //     anchor.remove();
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('✅ در حال باز کردن صفحه ذخیره تماس...'),
  //           duration: Duration(seconds: 3),
  //         ),
  //       );
  //     }
  //   } else {
  //     // native (اندروید/iOS)
  //     final directory = await getTemporaryDirectory();
  //     final file = File('${directory.path}/$fileName');
  //     await file.writeAsString(vcfContent);
  //
  //     await Share.shareXFiles(
  //       [XFile(file.path, mimeType: 'text/vcard')],
  //       text: 'ذخیره تماس $firstName $lastName',
  //     );
  //   }
  // }
  // Future<void> _saveContact(BuildContext context) async {
  //   final vCard = VCard();
  //
  //   vCard.firstName = firstName;
  //   vCard.lastName = lastName;
  //   vCard.cellPhone = phone;           // شماره موبایل
  //   vCard.email = email;
  //   vCard.url = website;
  //   vCard.organization = organization;
  //   vCard.jobTitle = jobTitle;
  //
  //   final vcfContent = vCard.getFormattedString();
  //   final fileName = "${firstName}_$lastName.vcf";
  //
  //   if (kIsWeb) {
  //     // ========== PWA / وب ==========
  //     final bytes = utf8.encode(vcfContent);
  //     final blob = html.Blob([bytes], 'text/vcard;charset=utf-8');
  //     final url = html.Url.createObjectUrlFromBlob(blob);
  //
  //     final anchor = html.AnchorElement(href: url)
  //       ..setAttribute('download', fileName)
  //       ..style.display = 'none';
  //
  //     html.document.body!.append(anchor);
  //     anchor.click();
  //
  //     html.Url.revokeObjectUrl(url);
  //     anchor.remove();
  //
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('✅ فایل vcf دانلود شد. روی فایل بزن تا به مخاطبین اضافه بشه'),
  //           duration: Duration(seconds: 5),
  //         ),
  //       );
  //     }
  //   } else {
  //     // ========== اندروید / iOS ==========
  //     final directory = await getTemporaryDirectory();
  //     final file = File('${directory.path}/$fileName');
  //     await file.writeAsString(vcfContent);
  //
  //     await Share.shareXFiles(
  //       [XFile(file.path)],
  //       text: 'ذخیره تماس $firstName $lastName',
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('پروفایل من'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 80,
                backgroundImage: const AssetImage('assets/profile.jpg'),
                backgroundColor: Colors.grey[300],
              ),
              const SizedBox(height: 32),
              Text(
                '$firstName $lastName',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(phone, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              Text(email, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text(website, style: const TextStyle(fontSize: 18)),
              if (organization != null) ...[
                const SizedBox(height: 8),
                Text(organization!, style: const TextStyle(fontSize: 17)),
              ],
              const SizedBox(height: 60),

              ElevatedButton.icon(
                onPressed: () => _saveContact(context),
                icon: const Icon(Icons.person_add, size: 32),
                label: const Text(
                  'ذخیره در مخاطبین',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'روی گوشی تست کن\nفایل دانلود می‌شه و خودش dialog ذخیره تماس رو باز می‌کنه',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}