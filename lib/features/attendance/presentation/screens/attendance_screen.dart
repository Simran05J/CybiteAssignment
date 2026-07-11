import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../utils/app_colors.dart';
import '../../domain/models/attendance_model.dart';
import '../../domain/services/attendance_service.dart';
import '../controllers/attendance_controller.dart';
import '../../widgets/attendance_calendar.dart';
import '../../widgets/attendance_legend.dart';
import '../../widgets/attendance_progress_ring.dart';
import '../../widgets/subject_analytics_list.dart';

/// Screen displaying detailed attendance metrics, calendars, and analytics.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final AttendanceService _service = AttendanceService();
  final AttendanceController _controller = AttendanceController();
  final User? _user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
    if (_user != null) {
      _service.seedMockDataIfEmpty(_user!.uid);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Unauthenticated user.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          StreamBuilder<AttendanceModel>(
            stream: _service.getAttendanceStream(_user!.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              final attendance = snapshot.data;
              if (attendance == null || attendance.history.isEmpty) {
                return _buildEmptyState();
              }

              // Compute stats for selected month
              final month = _controller.selectedDate.month;
              final year = _controller.selectedDate.year;
              final monthlyStats = _service.calculateMonthlySummary(attendance, month, year);

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Overview Card
                    _buildOverviewCard(attendance, monthlyStats),
                    const SizedBox(height: 24),

                    // Calendar Card Container
                    _buildCalendarSection(attendance, monthlyStats),
                    const SizedBox(height: 24),

                    // Subject Analytics
                    SubjectAnalyticsList(subjectWise: attendance.subjectWise),
                    const SizedBox(height: 24),

                    // Download Report button
                    _buildDownloadButton(attendance.uid),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
          
          // Downloading indicator overlay
          if (_controller.isDownloading)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Generating PDF report...',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Overview Card
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildOverviewCard(AttendanceModel attendance, Map<String, dynamic> monthlyStats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Progress Ring
              AttendanceProgressRing(
                percentage: attendance.percentage,
                size: 96,
                strokeWidth: 8,
              ),
              const SizedBox(width: 20),
              // Side description
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attendance Insight',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'You require 75.0% minimum attendance to be eligible for final examinations.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          // Counts grid cards
          Row(
            children: [
              _buildCountBox('PRESENT', '${attendance.presentCount} Days', AppColors.success),
              const SizedBox(width: 10),
              _buildCountBox('ABSENT', '${attendance.absentCount} Days', AppColors.error),
              const SizedBox(width: 10),
              _buildCountBox('TOTAL WORKING', '${attendance.totalCount} Days', AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Calendar Section
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildCalendarSection(AttendanceModel attendance, Map<String, dynamic> monthlyStats) {
    final monthName = DateFormat('MMMM yyyy').format(_controller.selectedDate);
    final int presentDays = monthlyStats['present'];
    final int absentDays = monthlyStats['absent'];
    final double monthPct = monthlyStats['percentage'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          // Month navigation header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary, size: 20),
                onPressed: () => _controller.changeMonth(-1),
              ),
              Text(
                monthName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 20),
                onPressed: () => _controller.changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Monthly summary badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Monthly: ${monthPct.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Present: $presentDays  |  Absent: $absentDays',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Attendance Calendar Grid
          AttendanceCalendar(
            selectedMonth: _controller.selectedDate,
            history: attendance.history,
          ),
          const SizedBox(height: 20),
          // Color Legend
          const AttendanceLegend(),
        ],
      ),
    );
  }

  // Help getters for inline monthly text safely formatting counts
  String get _presentDaysLabel => 'Present';

  // ─────────────────────────────────────────────────────────────────────────────
  // Report Download Button
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildDownloadButton(String uid) {
    final studentName = _user?.displayName ?? 'Student';
    return ElevatedButton.icon(
      onPressed: () => _controller.downloadReport(context, studentName, uid),
      icon: const Icon(Icons.file_download_outlined, color: Colors.white),
      label: const Text('Download Attendance Report'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        shadowColor: AppColors.primary.withOpacity(0.24),
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // State Views
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Error Loading Attendance',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() {}),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today_rounded, color: AppColors.textHint, size: 48),
            const SizedBox(height: 16),
            const Text(
              'No Attendance Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'No attendance logs could be retrieved for your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _service.seedMockDataIfEmpty(_user!.uid),
              child: const Text('Seed Mock Data'),
            ),
          ],
        ),
      ),
    );
  }
}
