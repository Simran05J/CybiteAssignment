import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../domain/models/attendance_model.dart';

/// Renders individual subject-wise attendance analytics.
class SubjectAnalyticsList extends StatelessWidget {
  final Map<String, SubjectAttendance> subjectWise;

  const SubjectAnalyticsList({
    super.key,
    required this.subjectWise,
  });

  @override
  Widget build(BuildContext context) {
    if (subjectWise.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Center(
          child: Text(
            'No subject statistics available.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    final subjects = subjectWise.values.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subject-wise Analytics',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.divider),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: subjects.length,
              separatorBuilder: (context, index) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return _buildSubjectRow(subject);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectRow(SubjectAttendance subject) {
    final pctString = subject.percentage.toStringAsFixed(1);
    final bool isOnTrack = subject.percentage >= 75.0;
    final Color healthColor = isOnTrack ? AppColors.success : AppColors.error;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  subject.subjectName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${subject.presentCount}/${subject.totalCount}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$pctString%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: healthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Custom styled horizontal progress indicator
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 7,
              child: LinearProgressIndicator(
                value: subject.totalCount > 0 ? subject.presentCount / subject.totalCount : 0.0,
                backgroundColor: AppColors.primarySurface,
                valueColor: AlwaysStoppedAnimation<Color>(healthColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
