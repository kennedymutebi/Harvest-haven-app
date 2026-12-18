/// Safe JSON parsing helpers for Django REST Framework responses.
///
/// Handles numeric values returned as `int`, `double`, or numeric strings
/// (e.g. `"1000.00"`), nullable strings, booleans, dates, and paginated lists.
class JsonParsers {
  JsonParsers._();

  /// Safely parses an integer from `int`, `double`, numeric `String`
  /// (including decimals like `"1000.00"` or formatted `"1,000.00"`), or `null`.
  static int parseInt(Object? value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final cleaned = value.trim().replaceAll(',', '');
      if (cleaned.isEmpty) return fallback;
      final parsedInt = int.tryParse(cleaned);
      if (parsedInt != null) return parsedInt;
      final parsedNum = double.tryParse(cleaned);
      if (parsedNum != null && parsedNum.isFinite) return parsedNum.round();
    }
    return fallback;
  }

  /// Safely parses a double from `num`, numeric `String`, or `null`.
  static double parseDouble(Object? value, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is double) return value.isFinite ? value : fallback;
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value.trim().replaceAll(',', '');
      if (cleaned.isEmpty) return fallback;
      final parsed = double.tryParse(cleaned);
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return fallback;
  }

  /// Safely parses a non-null string.
  static String parseString(Object? value, {String fallback = ''}) {
    if (value == null) return fallback;
    if (value is String) return value;
    return value.toString();
  }

  /// Safely parses a nullable string.
  static String? parseNullableString(
    Object? value, {
    bool emptyAsNull = false,
  }) {
    if (value == null) return null;
    final str = value is String ? value : value.toString();
    if (emptyAsNull && str.trim().isEmpty) return null;
    return str;
  }

  /// Safely parses a boolean from `bool`, `num`, or `"true"`/`"false"`/`"1"`/`"0"`.
  static bool parseBool(Object? value, {bool fallback = false}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1' || lower == 'yes') return true;
      if (lower == 'false' || lower == '0' || lower == 'no') return false;
    }
    return fallback;
  }

  /// Safely parses a [DateTime] from an ISO-8601 date or datetime string.
  static DateTime? parseNullableDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return DateTime.tryParse(trimmed);
    }
    return null;
  }

  /// Safely parses a non-null [DateTime], falling back to [fallback] or epoch.
  static DateTime parseDateTime(Object? value, {DateTime? fallback}) {
    return parseNullableDateTime(value) ??
        fallback ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  /// Extracts a list of JSON maps from either a raw JSON list or an object
  /// containing one of [keys] (e.g. `['results', 'entries', 'items']`).
  static List<Map<String, dynamic>> extractMapList(
    Object? data, [
    List<String> keys = const ['results', 'entries', 'items', 'data'],
  ]) {
    List<dynamic>? raw;
    if (data is List<dynamic>) {
      raw = data;
    } else if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final candidate = data[key];
        if (candidate is List<dynamic>) {
          raw = candidate;
          break;
        }
      }
    }
    if (raw == null) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  }

  /// Safely converts an untyped dynamic JSON object into `Map<String, dynamic>`.
  static Map<String, dynamic> asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map<dynamic, dynamic>) return Map<String, dynamic>.from(data);
    return const <String, dynamic>{};
  }
}
