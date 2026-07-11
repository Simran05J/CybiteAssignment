import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

/// Circular progress ring representing overall attendance percentage.
class AttendanceProgressRing extends StatelessWidget {
  final double percentage;
  final double size;
  final double strokeWidth;

  const AttendanceProgressRing({
    super.key,
    required this.percentage,
    this.size = 120,
    this.strokeWidth = 10,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOnTrack = percentage >= 75.0;
    final color = isOnTrack ? AppColors.success : AppColors.error;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: percentage / 100,
              strokeWidth: strokeWidth,
              backgroundColor: AppColors.primarySurface,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Avg. Attendance',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
