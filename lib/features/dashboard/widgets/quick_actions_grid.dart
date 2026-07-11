import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

enum QuickActionType {
  attendance,
  timetable,
  homework,
  announcements,
}

/// Action item configuration.
class _QuickActionItem {
  final QuickActionType type;
  final String title;
  final IconData icon;
  final Color baseColor;
  final String subtitle;

  const _QuickActionItem({
    required this.type,
    required this.title,
    required this.icon,
    required this.baseColor,
    required this.subtitle,
  });
}

/// Grid of quick action buttons.
class QuickActionsGrid extends StatelessWidget {
  final Function(QuickActionType) onActionTap;

  const QuickActionsGrid({
    super.key,
    required this.onActionTap,
  });

  static const List<_QuickActionItem> _items = [
    _QuickActionItem(
      type: QuickActionType.attendance,
      title: 'Attendance',
      subtitle: 'Track presence',
      icon: Icons.check_circle_outline_rounded,
      baseColor: Color(0xFF2E7D32), // Green
    ),
    _QuickActionItem(
      type: QuickActionType.timetable,
      title: 'Timetable',
      subtitle: 'Today\'s periods',
      icon: Icons.calendar_today_rounded,
      baseColor: Color(0xFF7B1FA2), // Purple
    ),
    _QuickActionItem(
      type: QuickActionType.homework,
      title: 'Homework',
      subtitle: 'Assigned tasks',
      icon: Icons.assignment_outlined,
      baseColor: Color(0xFFE65100), // Orange
    ),
    _QuickActionItem(
      type: QuickActionType.announcements,
      title: 'Circulars',
      subtitle: 'School news',
      icon: Icons.campaign_outlined,
      baseColor: Color(0xFF00838F), // Teal
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            return _buildActionCard(context, item);
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, _QuickActionItem item) {
    final lightColor = item.baseColor.withOpacity(0.08);

    return InkWell(
      onTap: () => onActionTap(item.type),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon container with soft background color
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.icon,
                color: item.baseColor,
                size: 24,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
