import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

/// Top overview cards showcasing counts for pending, completed, and total homework.
class HomeworkOverviewCards extends StatelessWidget {
  final int pendingCount;
  final int completedCount;
  final int totalCount;

  const HomeworkOverviewCards({
    super.key,
    required this.pendingCount,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildMetricBox('PENDING', '$pendingCount', AppColors.warning),
        const SizedBox(width: 10),
        _buildMetricBox('COMPLETED', '$completedCount', AppColors.success),
        const SizedBox(width: 10),
        _buildMetricBox('TOTAL TASKS', '$totalCount', AppColors.primary),
      ],
    );
  }

  Widget _buildMetricBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
