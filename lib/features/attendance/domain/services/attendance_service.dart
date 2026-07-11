import 'dart:async';
import '../../domain/models/attendance_model.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/repositories/attendance_repository_impl.dart';

/// Business service layer to handle calculations and report simulations for Attendance.
class AttendanceService {
  final AttendanceRepository _repository = AttendanceRepositoryImpl();

  /// Exposes the attendance stream for a student.
  Stream<AttendanceModel> getAttendanceStream(String uid) {
    return _repository.getAttendance(uid);
  }

  /// Triggers default database seeding if empty.
  Future<void> seedMockDataIfEmpty(String uid) async {
    await _repository.seedMockDataIfEmpty(uid);
  }

  /// Calculates attendance summary for a specific month (e.g. Month = 7 for July).
  ///
  /// Returns a map with keys: 'present', 'absent', 'holiday', 'total', 'percentage'.
  Map<String, dynamic> calculateMonthlySummary(AttendanceModel attendance, int month, int year) {
    int present = 0;
    int absent = 0;
    int holiday = 0;

    attendance.history.forEach((dateStr, status) {
      try {
        final date = DateTime.parse(dateStr);
        if (date.month == month && date.year == year) {
          if (status == 'present') {
            present++;
          } else if (status == 'absent') {
            absent++;
          } else if (status == 'holiday') {
            holiday++;
          }
        }
      } catch (_) {
        // Skip unparseable dates
      }
    });

    final int totalWorking = present + absent;
    final double percentage = totalWorking > 0 ? (present / totalWorking) * 100 : 0.0;

    return {
      'present': present,
      'absent': absent,
      'holiday': holiday,
      'total': totalWorking,
      'percentage': percentage,
    };
  }

  /// Simulates generating a PDF report for download.
  ///
  /// Delays 2 seconds to simulate processing, then returns a mock download URL.
  Future<String> simulateReportDownload(String studentName, String uid) async {
    await Future.delayed(const Duration(seconds: 2));
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'https://ryan-erp.edu/reports/attendance_${uid}_$timestamp.pdf';
  }
}
