import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

/// Customized search bar widget for filtering homework assignments by keyword.
class HomeworkSearchBar extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  const HomeworkSearchBar({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<HomeworkSearchBar> createState() => _HomeworkSearchBarState();
}

class _HomeworkSearchBarState extends State<HomeworkSearchBar> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _textController,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: 'Search by title, description or subject...',
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
          suffixIcon: _textController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppColors.textHint, size: 18),
                  onPressed: () {
                    _textController.clear();
                    widget.onChanged('');
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: false,
        ),
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      ),
    );
  }
}
