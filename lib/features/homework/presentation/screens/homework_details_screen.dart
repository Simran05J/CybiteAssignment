import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../utils/app_colors.dart';
import '../../domain/models/homework_model.dart';
import '../../domain/services/homework_service.dart';

/// Screen displaying comprehensive details of a single homework assignment.
class HomeworkDetailsScreen extends StatefulWidget {
  final String homeworkId;
  final String studentUid;

  const HomeworkDetailsScreen({
    super.key,
    required this.homeworkId,
    required this.studentUid,
  });

  @override
  State<HomeworkDetailsScreen> createState() => _HomeworkDetailsScreenState();
}

class _HomeworkDetailsScreenState extends State<HomeworkDetailsScreen> {
  final HomeworkService _service = HomeworkService();
  bool _isUploading = false;

  /// Toggles the submission status of the homework.
  Future<void> _toggleSubmission(HomeworkModel homework, bool isSubmit) async {
    final messenger = ScaffoldMessenger.of(context);
    
    if (isSubmit) {
      // Simulate file upload progress
      setState(() {
        _isUploading = true;
      });
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      setState(() {
        _isUploading = false;
      });
    }

    try {
      await _service.toggleHomeworkCompletion(homework.id, widget.studentUid, isSubmit);
      messenger.showSnackBar(
        SnackBar(
          content: Text(isSubmit ? 'Assignment submitted successfully!' : 'Submission recalled successfully.'),
          backgroundColor: isSubmit ? AppColors.success : AppColors.warning,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to update submission: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeworkModel>(
      stream: _service.getHomeworkDetailsStream(widget.homeworkId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Homework Details')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to Load Details',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final homework = snapshot.data;
        if (homework == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Homework Details')),
            body: const Center(
              child: Text('Homework not found.'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Assignment Details'),
            elevation: 0,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(homework),
                    const SizedBox(height: 20),
                    _buildTimelineCard(homework),
                    const SizedBox(height: 20),
                    _buildTeacherCard(homework),
                    const SizedBox(height: 20),
                    _buildDescriptionCard(homework),
                    const SizedBox(height: 20),
                    _buildInstructionsCard(homework),
                    const SizedBox(height: 20),
                    _buildReferenceCard(homework),
                    const SizedBox(height: 20),
                    _buildFeedbackCard(homework),
                  ],
                ),
              ),
              if (_isUploading) _buildUploadOverlay(),
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildActionFooter(homework),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── UI Sections ────────────────────────────────────────────────────────────

  Widget _buildHeaderCard(HomeworkModel homework) {
    final isCompleted = homework.isCompletedBy(widget.studentUid);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  homework.subject.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.success.withOpacity(0.08)
                      : AppColors.warning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isCompleted ? 'SUBMITTED' : 'PENDING',
                  style: TextStyle(
                    color: isCompleted ? AppColors.success : AppColors.warning,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            homework.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.bookmark_border_rounded, size: 16, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text(
                'Maximum Marks: ${homework.maxMarks}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(HomeworkModel homework) {
    final isCompleted = homework.isCompletedBy(widget.studentUid);
    final hasFeedback = homework.feedback != null && homework.feedback!.isNotEmpty;

    final assignedDateStr = DateFormat('MMM dd, hh:mm a').format(homework.createdAt);
    final dueDateStr = DateFormat('MMM dd, hh:mm a').format(homework.dueDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Submission Progress',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 20),
          _buildTimelineItem(
            title: 'Assignment Assigned',
            subtitle: 'Assigned on $assignedDateStr',
            isDone: true,
            isLast: false,
          ),
          _buildTimelineItem(
            title: 'Submitted by Student',
            subtitle: isCompleted ? 'Marked complete / uploaded' : 'Pending upload',
            isDone: isCompleted,
            isLast: false,
          ),
          _buildTimelineItem(
            title: 'Graded & Evaluated',
            subtitle: hasFeedback ? 'Evaluated by teacher' : 'Awaiting grading',
            isDone: hasFeedback,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppColors.success : Colors.grey[200],
              ),
              child: Icon(
                isDone ? Icons.check : Icons.circle_outlined,
                size: 13,
                color: isDone ? Colors.white : Colors.grey[500],
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 38,
                color: isDone ? AppColors.success : Colors.grey[200],
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDone ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textHint,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeacherCard(HomeworkModel homework) {
    final assignedStr = DateFormat('MMM dd, yyyy').format(homework.createdAt);
    final dueStr = DateFormat('MMM dd, yyyy').format(homework.dueDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primarySurface,
            radius: 20,
            child: const Icon(Icons.person_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  homework.teacher,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Assigned: $assignedStr | Due: $dueStr',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(HomeworkModel homework) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Assignment Description',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            homework.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard(HomeworkModel homework) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Submission Instructions',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 14),
          ...homework.instructions.map((inst) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.arrow_right_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      inst,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReferenceCard(HomeworkModel homework) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reference Materials & Attachments',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 14),
          ...homework.attachments.map((file) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: Colors.grey[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: AppColors.divider),
              ),
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.insert_drive_file_rounded, color: AppColors.primary),
                title: Text(file, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                trailing: IconButton(
                  icon: const Icon(Icons.download_for_offline_rounded, color: AppColors.primary),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Downloading $file...')),
                    );
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(HomeworkModel homework) {
    final isCompleted = homework.isCompletedBy(widget.studentUid);
    final feedbackText = homework.feedback;
    final hasFeedback = feedbackText != null && feedbackText.isNotEmpty;

    if (!isCompleted) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Teacher Evaluation & Feedback',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: hasFeedback ? AppColors.success.withOpacity(0.04) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasFeedback ? AppColors.success.withOpacity(0.12) : AppColors.divider,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  hasFeedback ? Icons.comment_bank_rounded : Icons.info_outline_rounded,
                  color: hasFeedback ? AppColors.success : AppColors.textHint,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasFeedback ? feedbackText : 'Submission received. Evaluation is currently pending.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: hasFeedback ? AppColors.textPrimary : AppColors.textSecondary,
                      fontStyle: hasFeedback ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionFooter(HomeworkModel homework) {
    final isCompleted = homework.isCompletedBy(widget.studentUid);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider.withOpacity(0.5))),
      ),
      child: isCompleted
          ? ElevatedButton.icon(
              onPressed: () => _toggleSubmission(homework, false),
              icon: const Icon(Icons.undo_rounded, color: Colors.white),
              label: const Text('Recall Submission'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            )
          : ElevatedButton.icon(
              onPressed: () => _toggleSubmission(homework, true),
              icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white),
              label: const Text('Upload & Submit Assignment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
    );
  }

  Widget _buildUploadOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.4),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: const Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  'Uploading attachment file...',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 6),
                Text(
                  'Compressing and sending to server',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
