import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

/// Row of Filter Chips for status selections and subjects.
class HomeworkFilterChips extends StatelessWidget {
  final String activeStatus;
  final ValueChanged<String> onStatusChanged;
  
  final String activeSubject;
  final List<String> subjects;
  final ValueChanged<String> onSubjectChanged;

  const HomeworkFilterChips({
    super.key,
    required this.activeStatus,
    required this.onStatusChanged,
    required this.activeSubject,
    required this.subjects,
    required this.onSubjectChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Chips row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildChoiceChip('All Tasks', 'all', activeStatus == 'all', (val) => onStatusChanged('all')),
              const SizedBox(width: 8),
              _buildChoiceChip('Pending', 'pending', activeStatus == 'pending', (val) => onStatusChanged('pending')),
              const SizedBox(width: 8),
              _buildChoiceChip('Completed', 'completed', activeStatus == 'completed', (val) => onStatusChanged('completed')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Subject Chips row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: subjects.map((subj) {
              final isSelected = activeSubject == subj;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    subj,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (val) => onSubjectChanged(subj),
                  selectedColor: AppColors.primarySurface,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.divider,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  showCheckmark: false,
                  elevation: 0,
                  pressElevation: 0,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceChip(
    String label,
    String value,
    bool isSelected,
    ValueChanged<bool> onSelected,
  ) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
      ),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.divider,
        ),
      ),
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
    );
  }
}
