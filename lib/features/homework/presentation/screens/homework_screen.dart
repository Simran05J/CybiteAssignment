import 'package:flutter/material.dart';
import '../controllers/homework_controller.dart';
import '../../widgets/homework_card.dart';
import '../../widgets/homework_filter_chips.dart';
import '../../widgets/homework_overview_cards.dart';
import '../../widgets/homework_search_bar.dart';
import '../../../../utils/app_colors.dart';

/// Screen listing all homework assignments with search, status filters, and overview cards.
class HomeworkScreen extends StatefulWidget {
  final String classId;
  final String studentUid;

  const HomeworkScreen({
    super.key,
    required this.classId,
    required this.studentUid,
  });

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  late final HomeworkController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeworkController(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Homework'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading assignments...',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_controller.errorMessage.isNotEmpty) {
      return _buildErrorState(_controller.errorMessage);
    }

    final homeworkList = _controller.filteredHomework;

    return Column(
      children: [
        // Non-scrollable Header Panel: Metrics, Search, Chips
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Summary Cards
              HomeworkOverviewCards(
                pendingCount: _controller.pendingCount,
                completedCount: _controller.completedCount,
                totalCount: _controller.totalCount,
              ),
              const SizedBox(height: 16),
              // Search Input
              HomeworkSearchBar(
                initialValue: _controller.searchQuery,
                onChanged: _controller.setSearchQuery,
              ),
              const SizedBox(height: 14),
              // Horizontal filters
              HomeworkFilterChips(
                activeStatus: _controller.statusFilter,
                onStatusChanged: _controller.setStatusFilter,
                activeSubject: _controller.selectedSubject,
                subjects: _controller.availableSubjects,
                onSubjectChanged: _controller.setSelectedSubject,
              ),
            ],
          ),
        ),
        
        // Scrollable Homework List with Pull-to-refresh
        Expanded(
          child: RefreshIndicator(
            onRefresh: _controller.refresh,
            color: AppColors.primary,
            child: homeworkList.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    itemCount: homeworkList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final item = homeworkList[index];
                      return HomeworkCard(
                        homework: item,
                        studentUid: widget.studentUid,
                        onToggle: (isCompleted) async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await _controller.toggleHomeworkCompletion(item.id, isCompleted);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  isCompleted
                                      ? 'Homework marked completed!'
                                      : 'Homework marked pending.',
                                ),
                                backgroundColor: isCompleted ? AppColors.success : AppColors.warning,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Failed to update homework: $e'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // ── State Screens ──────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    final bool hasSearchActive = _controller.searchQuery.isNotEmpty || _controller.selectedSubject != 'All';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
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
                  child: Icon(
                    hasSearchActive ? Icons.search_off_rounded : Icons.assignment_turned_in_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  hasSearchActive ? 'No Matching Homework' : 'No Homework Found',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasSearchActive
                      ? 'Try refining your search terms or changing your subject filter.'
                      : 'You are all caught up! There are no assignments assigned here.',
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
              'Error Loading Homework',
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
