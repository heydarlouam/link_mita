// lib/core/presentation/utils/date_utils.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shamsi_date/shamsi_date.dart';

class DateUtils_tm {
  static String toPersianDate(DateTime? date) {
    if (date == null) return '';
    try {
      final persianDate = Jalali.fromDateTime(date);
      return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  static String toPersianDateDisplay(DateTime? date) {
    if (date == null) return '';
    try {
      final persianDate = Jalali.fromDateTime(date);
      const monthNames = [
        'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
        'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
      ];
      return '${persianDate.day} ${monthNames[persianDate.month - 1]} ${persianDate.year}';
    } catch (e) {
      return '';
    }
  }
}

class Validator {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'لطفاً نام و نام خانوادگی را وارد کنید';
    }
    if (value.trim().length < 3) {
      return 'نام باید حداقل ۳ کاراکتر باشد';
    }
    if (value.trim().length > 50) {
      return 'نام نباید بیشتر از ۵۰ کاراکتر باشد';
    }
    final RegExp regex = RegExp(r'^[\u0600-\u06FF\s\w]{3,50}$');
    if (!regex.hasMatch(value.trim())) {
      return 'نام معتبر نیست (فقط حروف فارسی و انگلیسی)';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'لطفاً شماره تماس را وارد کنید';
    }
    final RegExp regex = RegExp(r'^09[0-9]{9}$');
    if (!regex.hasMatch(value.trim())) {
      return 'شماره تماس معتبر نیست (مثال: 09123456789)';
    }
    return null;
  }
}

class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final String newText = _toEnglish(newValue.text);
    if (newText == newValue.text) return newValue;

    int newOffset = newValue.selection.baseOffset;
    if (newOffset > newText.length) {
      newOffset = newText.length;
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  String _toEnglish(String input) {
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    String result = input;
    for (int i = 0; i < persian.length; i++) {
      result = result.replaceAll(persian[i], english[i]);
    }
    return result;
  }
}