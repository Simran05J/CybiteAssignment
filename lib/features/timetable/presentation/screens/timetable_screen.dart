import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../utils/app_colors.dart';
import '../../widgets/period_card.dart';
import '../controllers/timetable_controller.dart';

/// Screen displaying the student's weekly timetable with status alerts.
class TimetableScreen extends StatefulWidget {
  final String classId;
  final String studentUid;

  const TimetableScreen({
    super.key,
    required this.classId,
    required this.studentUid,
  });

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  late final TimetableController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TimetableController(
      classId: widget.classId,
      studentUid: widget.studentUid,
    );
    _controller.addListener(_onControllerUpdate);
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

  String _getTodayWeekdayName() {
    return DateFormat('EEEE').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('School Timetable'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildDaySelector(),
          Expanded(child: _buildPeriodsFeed()),
        ],
      ),
    );
  }

  // ── Day Selector Row ────────────────────────────────────────────────────────

  Widget _buildDaySelector() {
    final today = _getTodayWeekdayName();

    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _controller.availableDays.map((day) {
            final isSelected = _controller.selectedDay == day;
            final isToday = today.toLowerCase() == day.toLowerCase();

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      day.substring(0, 3).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? Colors.white : AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
                selected: isSelected,
                onSelected: (val) {
                  if (val) {
                    _controller.selectDay(day);
                  }
                },
                selectedColor: AppColors.primary,
                backgroundColor: isToday 
                    ? AppColors.success.withOpacity(0.06) 
                    : Colors.grey[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected 
                        ? AppColors.primary 
                        : (isToday ? AppColors.success.withOpacity(0.3) : AppColors.divider),
                    width: isToday && !isSelected ? 1.5 : 1.0,
                  ),
                ),
                showCheckmark: false,
                elevation: 0,
                pressElevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Period Feeds ────────────────────────────────────────────────────────────

  Widget _buildPeriodsFeed() {
    if (_controller.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading timetable periods...',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (_controller.errorMessage.isNotEmpty) {
      return _buildErrorState(_controller.errorMessage);
    }

    final periods = _controller.periods;

    return RefreshIndicator(
      onRefresh: _controller.refresh,
      color: AppColors.primary,
      child: periods.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(20),
              itemCount: periods.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final period = periods[index];
                final status = period.getStatus(_controller.currentLocalTime, _controller.selectedDay);
                return PeriodCard(
                  period: period,
                  status: status,
                );
              },
            ),
    );
  }

  // ── UI States ──────────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.18),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.event_busy_rounded,
                    size: 44,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No Lectures Today',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'There are no classes scheduled for ${_controller.selectedDay}. Enjoy your day off!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Error Loading Timetable',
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
              onPressed: _controller.refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
