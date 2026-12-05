/// Lenient JSON readers: the backend sends BigDecimal as a number or a decimal string, ids as strings or numbers.
class JsonHelper {
  static num? toNum(Object? raw) =>
      raw is num ? raw : num.tryParse(raw?.toString() ?? '');

  static int? toInt(Object? raw) => toNum(raw)?.toInt();

  static String? toStr(Object? raw) => raw?.toString();

  static Map<String, dynamic>? toMap(Object? raw) =>
      raw is Map<String, dynamic> ? raw : null;

  static List<T> toList<T>(
    Object? raw,
    T Function(Map<String, dynamic>) item,
  ) => raw is List
      ? raw.whereType<Map<String, dynamic>>().map(item).toList()
      : <T>[];

  /// A numeric id as a JSON number (Long on the backend), else the text as is.
  static Object? idToJson(String? id) =>
      id == null ? null : (int.tryParse(id) ?? id);
}
