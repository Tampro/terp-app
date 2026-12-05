import 'package:intl/intl.dart';

class PriceConverterHelper {
  static final NumberFormat _krw = NumberFormat.currency(
    locale: 'ko_KR',
    symbol: '₩',
    decimalDigits: 0,
  );

  /// KRW, no decimals: 12500 → ₩12,500. Accepts the backend's number or decimal string.
  static String convertPrice(Object? won) {
    final value = won is num ? won : num.tryParse(won?.toString() ?? '');
    return _krw.format(value ?? 0);
  }
}
