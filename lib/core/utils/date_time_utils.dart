import 'package:intl/intl.dart';

final class DateTimeUtils {
  static String yMd(DateTime dt) => DateFormat.yMMMd().format(dt);
  static String hm(DateTime dt) => DateFormat.Hm().format(dt);

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

