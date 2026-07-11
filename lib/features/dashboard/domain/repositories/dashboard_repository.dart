import '../models/dashboard_data.dart';

/// Repository interface exposing streams and actions for the Student Dashboard.
abstract class DashboardRepository {
  /// Stream of student profile updates.
  Stream<StudentProfile> getStudentProfile(String uid);

  /// Stream of student attendance statistics.
  Stream<AttendanceSummary> getAttendanceSummary(String uid);

  /// Stream of periods scheduled for a given class on a specific weekday.
  Stream<List<TimetablePeriod>> getTodayTimetable(String classId, String dayOfWeek);

  /// Stream of pending/active homework for the student's class.
  Stream<List<HomeworkItem>> getPendingHomework(String classId, String uid);

  /// Stream of latest general or class-targeted school announcements.
  Stream<List<AnnouncementItem>> getAnnouncements(String classId);

  /// Toggle completion state of a homework assignment.
  Future<void> toggleHomeworkCompletion(String homeworkId, String uid, bool isCompleted);

  /// Helper to trigger mock seeding when the user is logged in.
  Future<void> seedMockDataIfEmpty(String uid, {String classId = '10-A'});
}
