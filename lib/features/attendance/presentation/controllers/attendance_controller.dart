import 'package:flutter/material.dart';
import '../../domain/services/attendance_service.dart';

/// Controller managing UI state for the Attendance Screen.
class AttendanceController extends ChangeNotifier {
  final AttendanceService _service = AttendanceService();

  DateTime _selectedDate = DateTime.now();
  bool _isDownloading = false;

  DateTime get selectedDate => _selectedDate;
  bool get isDownloading => _isDownloading;

  /// Updates the active date/month view.
  void changeMonth(int offset) {
    // Add or subtract months from selected date
    _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + offset, 1);
    notifyListeners();
  }

  /// Sets a specific date.
  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  /// Triggers a simulated PDF report download.
  Future<void> downloadReport(
    BuildContext context,
    String studentName,
    String uid,
  ) async {
    if (_isDownloading) return;

    _isDownloading = true;
    notifyListeners();

    try {
      final downloadUrl = await _service.simulateReportDownload(studentName, uid);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.download_done_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Downloaded report: attendance_${selectedDate.month}_${selectedDate.year}.pdf'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isDownloading = false;
      notifyListeners();
    }
  }
}
