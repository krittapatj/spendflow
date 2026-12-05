import 'package:spendflow/shared/domain/value_objects/year_month.dart';

abstract final class AppDateUtils {
  static const List<String> thaiMonths = [
    'มกราคม',
    'กุมภาพันธ์',
    'มีนาคม',
    'เมษายน',
    'พฤษภาคม',
    'มิถุนายน',
    'กรกฎาคม',
    'สิงหาคม',
    'กันยายน',
    'ตุลาคม',
    'พฤศจิกายน',
    'ธันวาคม',
  ];

  static const List<String> thaiShortMonths = [
    'ม.ค.',
    'ก.พ.',
    'มี.ค.',
    'เม.ย.',
    'พ.ค.',
    'มิ.ย.',
    'ก.ค.',
    'ส.ค.',
    'ก.ย.',
    'ต.ค.',
    'พ.ย.',
    'ธ.ค.',
  ];

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String formatThaiMonth(YearMonth yearMonth) {
    final monthName = thaiMonths[yearMonth.month - 1];

    return '$monthName ${yearMonth.buddhistYear}';
  }

  static String formatThaiDate(DateTime date) {
    final monthName = thaiMonths[date.month - 1];

    final year = date.year + 543;

    return '${date.day} $monthName $year';
  }

  static String formatThaiShortDate(DateTime date) {
    final monthName = thaiShortMonths[date.month - 1];

    final year = date.year + 543;

    return '${date.day} $monthName $year';
  }

  static String toIsoDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');

    final month = date.month.toString().padLeft(2, '0');

    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static bool isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}
