import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../domain/models/dashboard_data.dart';

/// Renders a card displaying attendance progress and statistics.
class AttendanceSummaryCard extends StatelessWidget {
  final AttendanceSummary summary;

  const AttendanceSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final pctString = summary.percentage.toStringAsFixed(1);
    final bool isOnTrack = summary.percentage >= 75.0;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Attendance Summary',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOnTrack
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOnTrack ? 'On Track' : 'Low Attendance',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isOnTrack ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                // Circular Progress Gauge
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: summary.totalCount > 0
                            ? summary.presentCount / summary.totalCount
                            : 0.0,
                        strokeWidth: 8,
                        backgroundColor: AppColors.primarySurface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOnTrack ? AppColors.primaryLight : AppColors.error,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$pctString%',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isOnTrack ? AppColors.primary : AppColors.error,
                          ),
                        ),
                        const Text(
                          'Present',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                // Detailed stats column
                Expanded(
                  child: Column(
                    children: [
                      _buildStatRow(
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        label: 'Present Days',
                        value: '${summary.presentCount} Days',
                      ),
                      const SizedBox(height: 8),
                      _buildStatRow(
                        icon: Icons.cancel_rounded,
                        color: AppColors.error,
                        label: 'Absent Days',
                        value: '${summary.absentCount} Days',
                      ),
                      const SizedBox(height: 8),
                      _buildStatRow(
                        icon: Icons.calendar_month_rounded,
                        color: AppColors.info,
                        label: 'Total Classes',
                        value: '${summary.totalCount} Days',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
