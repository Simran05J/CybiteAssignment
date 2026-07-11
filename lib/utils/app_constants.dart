/// Application-wide constants for Ryan International School ERP Student App.
class AppConstants {
  AppConstants._(); // Prevent instantiation

  // App Identity
  static const String appName = 'Ryan International School';
  static const String appTagline = 'ERP Student App';
  static const String appFullName = 'Ryan International School ERP Student App';
  static const String appVersion = '1.0.0';

  // Route Names (to be used when navigation is implemented)
  static const String routeLogin = '/login';
  static const String routeOtp = '/otp';
  static const String routeDashboard = '/dashboard';
  static const String routeAttendance = '/attendance';
  static const String routeHomeworkList = '/homework';
  static const String routeHomeworkDetail = '/homework/detail';
  static const String routeTimetable = '/timetable';

  // UI Constants
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;

  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
}
