import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

/// Interactive grid calendar rendering colored attendance states.
class AttendanceCalendar extends StatelessWidget {
  final DateTime selectedMonth;
  final Map<String, String> history;

  const AttendanceCalendar({
    super.key,
    required this.selectedMonth,
    required this.history,
  });

  /// Check if date is today
  bool _isToday(int day) {
    final now = DateTime.now();
    return now.day == day && now.month == selectedMonth.month && now.year == selectedMonth.year;
  }

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    
    // weekday is 1 for Monday and 7 for Sunday.
    // We adjust it so that Monday is index 0.
    final int emptyLeadingCells = firstDayOfMonth.weekday - 1;

    final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      children: [
        // Weekday Titles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekdays.map((day) {
            return SizedBox(
              width: 38,
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHint,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Grid View for days
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.0,
          ),
          itemCount: emptyLeadingCells + daysInMonth,
          itemBuilder: (context, index) {
            if (index < emptyLeadingCells) {
              return const SizedBox.shrink(); // empty cell before start of month
            }

            final day = index - emptyLeadingCells + 1;
            final dayStr = day.toString().padLeft(2, '0');
            final monthStr = selectedMonth.month.toString().padLeft(2, '0');
            final dateKey = '${selectedMonth.year}-$monthStr-$dayStr';

            final status = history[dateKey];
            final isTodayDate = _isToday(day);

            return _buildDayCell(day, status, isTodayDate);
          },
        ),
      ],
    );
  }

  Widget _buildDayCell(int day, String? status, bool isToday) {
    Color? bgColor;
    Color textColor = AppColors.textPrimary;
    Border? border;

    if (status == 'present') {
      bgColor = AppColors.success.withOpacity(0.12);
      textColor = AppColors.success;
    } else if (status == 'absent') {
      bgColor = AppColors.error.withOpacity(0.12);
      textColor = AppColors.error;
    } else if (status == 'holiday') {
      bgColor = AppColors.warning.withOpacity(0.12);
      textColor = AppColors.warning;
    }

    if (isToday) {
      border = Border.all(color: AppColors.primary, width: 2);
      if (bgColor == null) {
        textColor = AppColors.primary;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor ?? Colors.white,
        shape: BoxShape.circle,
        border: border,
        boxShadow: bgColor == null && !isToday
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Center(
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 13,
            fontWeight: isToday || status != null ? FontWeight.w800 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
