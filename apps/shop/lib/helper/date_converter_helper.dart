import 'package:intl/intl.dart';

/// Dates are shown in the Asia/Seoul display zone (UTC+9, no daylight saving).
class DateConverterHelper {
  static const Duration _seoulOffset = Duration(hours: 9);

  static DateTime? toSeoul(String? iso) {
    final parsed = iso == null ? null : DateTime.tryParse(iso);
    return parsed?.toUtc().add(_seoulOffset);
  }

  /// 2026-12-05T01:00:00Z → 2026.12.05
  static String dateToDisplay(String? iso) {
    final date = toSeoul(iso);
    return date == null ? '' : DateFormat('yyyy.MM.dd').format(date);
  }

  /// 2026-12-05T01:00:00Z → 2026.12.05 10:00
  static String dateTimeToDisplay(String? iso) {
    final date = toSeoul(iso);
    return date == null ? '' : DateFormat('yyyy.MM.dd HH:mm').format(date);
  }
}
