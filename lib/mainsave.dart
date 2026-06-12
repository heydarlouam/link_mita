// فایل: lib/main1.dart
// کپی کن و اجرا کن - کاملاً آماده است

import 'package:flutter/material.dart';
import 'package:contact_card_flutter/contact_card_flutter.dart';
import 'dart:html' as html;
import 'package:flutter/foundation.dart' show kIsWeb;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ذخیره در مخاطبین',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ContactPage(),
    );
  }
}

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  // کنترلرهای متن
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ساخت کارت تماس'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // فیلد نام
              TextField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'نام',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 15),

              // فیلد نام خانوادگی
              TextField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'نام خانوادگی',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 15),

              // فیلد شماره تلفن
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'شماره موبایل',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 15),

              // فیلد ایمیل (اختیاری)
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'ایمیل (اختیاری)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 30),

              // دکمه ذخیره
              ElevatedButton(
                onPressed: _saveContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: const Text('ذخیره در مخاطبین'),
              ),

              const SizedBox(height: 20),

              // توضیحات
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Column(
                  children: [
                    Text(
                      'نحوه استفاده:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Text('1. اطلاعات خود را وارد کنید'),
                    Text('2. روی دکمه کلیک کنید'),
                    Text('3. فایل دانلود می‌شود'),
                    Text('4. فایل را باز کنید تا مخاطب ذخیره شود'),
                  ],

                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تابع ذخیره مخاطب
  Future<void> _saveContact() async {
    // اعتبارسنجی ورودی‌ها
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      // نمایش خطا
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لطفاً نام، نام خانوادگی و شماره تلفن را وارد کنید'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // ساخت vCard
    final vCard = CCard();
    vCard.firstName = _firstNameController.text;
    vCard.lastName = _lastNameController.text;
    vCard.cellPhone = _phoneController.text;

    if (_emailController.text.isNotEmpty) {
      vCard.email = _emailController.text;
    }

    vCard.version = '3.0';

    // دریافت محتوای vCard
    final vCardString = vCard.getFormattedString();

    // ذخیره یا دانلود فایل
    if (kIsWeb) {
      // مخصوص وب: دانلود خودکار
      final blob = html.Blob([vCardString], 'text/vcard');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', '${_firstNameController.text}_${_lastNameController.text}.vcf')
        ..click();
      html.Url.revokeObjectUrl(url);

      // نمایش پیام موفقیت
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فایل مخاطب با موفقیت ساخته شد! فایل دانلود شده را باز کنید.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // مخصوص موبایل
      await vCard.saveToFile('./${_firstNameController.text}_${_lastNameController.text}.vcf');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فایل مخاطب ذخیره شد. حالا فایل را از پوشه دانلود باز کنید.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}