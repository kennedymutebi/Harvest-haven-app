class AppDates {
  AppDates._();

  /// "Good Morning" before 12:00, "Good Afternoon" before 17:00, else evening.
  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}