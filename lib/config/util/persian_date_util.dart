import 'package:shamsi_date/shamsi_date.dart';

/// Names of the Persian (Jalali) calendar months, indexed 1-based.
const List<String> persianMonthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// Formats a Jalali date as e.g. "1 فروردین 1403".
String formatJalaliDate(Jalali date) =>
    '${date.day} ${persianMonthNames[date.month - 1]} ${date.year}';

/// Formats a "yyyy-mm-dd" Jalali date string, returning it unchanged on failure.
String formatJalaliDateString(String dateString) {
  try {
    final parts = dateString.split('-');
    if (parts.length == 3) {
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      return '$day ${persianMonthNames[month - 1]} $year';
    }
    return dateString;
  } catch (_) {
    return dateString;
  }
}
