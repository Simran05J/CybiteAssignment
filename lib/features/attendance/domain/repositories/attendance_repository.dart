import '../models/attendance_model.dart';

/// Repository interface handling attendance data operations.
abstract class AttendanceRepository {
  /// Streams real-time updates for a student's attendance.
  Stream<AttendanceModel> getAttendance(String uid);

  /// Saves or updates attendance records in the database.
  Future<void> saveAttendance(AttendanceModel attendance);

  /// Seeds default mock attendance history and subject metrics if missing.
  Future<void> seedMockDataIfEmpty(String uid);
}
