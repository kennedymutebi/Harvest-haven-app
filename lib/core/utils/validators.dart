class Validators {
  Validators._();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Returns [message] when the value is empty, otherwise null.
  static String? required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  static String? minLength(String? value, int min, String message) =>
      (value ?? '').length < min ? message : null;

  static String? matches(String? value, String other, String message) =>
      value == other ? null : message;

  static String? email(String? value, String message) =>
      _emailPattern.hasMatch((value ?? '').trim()) ? null : message;
}