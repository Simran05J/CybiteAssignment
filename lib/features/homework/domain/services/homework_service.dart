import 'dart:async';
import '../../domain/models/homework_model.dart';
import '../../domain/repositories/homework_repository.dart';
import '../../data/repositories/homework_repository_impl.dart';

/// Business service layer to handle search, filters, and actions for Homework.
class HomeworkService {
  final HomeworkRepository _repository = HomeworkRepositoryImpl();

  /// Streams real-time homework assignments for a class section.
  Stream<List<HomeworkModel>> getHomeworkStream(String classId) {
    return _repository.getHomeworkStream(classId);
  }

  /// Streams a single homework assignment's details.
  Stream<HomeworkModel> getHomeworkDetailsStream(String homeworkId) {
    return _repository.getHomeworkDetailsStream(homeworkId);
  }

  /// Toggles completion status.
  Future<void> toggleHomeworkCompletion(
    String homeworkId,
    String uid,
    bool isCompleted,
  ) async {
    await _repository.toggleHomeworkCompletion(homeworkId, uid, isCompleted);
  }

  /// Seeds default mock assignments if database is blank.
  Future<void> seedMockDataIfEmpty(String uid, String classId) async {
    await _repository.seedMockDataIfEmpty(uid, classId);
  }

  /// Performs search and filter operations in-memory on the loaded stream data.
  List<HomeworkModel> filterAndSearchHomework({
    required List<HomeworkModel> list,
    required String query,
    required String statusFilter, // 'all', 'pending', 'completed'
    required String uid,
    String? subjectFilter,
  }) {
    // 1. Status Filter
    var filtered = list.where((item) {
      final isCompleted = item.isCompletedBy(uid);
      if (statusFilter == 'pending') {
        return !isCompleted;
      } else if (statusFilter == 'completed') {
        return isCompleted;
      }
      return true; // 'all'
    }).toList();

    // 2. Subject Filter
    if (subjectFilter != null && subjectFilter.isNotEmpty && subjectFilter.toLowerCase() != 'all') {
      filtered = filtered.where(
        (item) => item.subject.toLowerCase() == subjectFilter.toLowerCase(),
      ).toList();
    }

    // 3. Text Search Query (matches title, description, or subject)
    if (query.trim().isNotEmpty) {
      final cleanQuery = query.toLowerCase().trim();
      filtered = filtered.where((item) {
        return item.title.toLowerCase().contains(cleanQuery) ||
            item.description.toLowerCase().contains(cleanQuery) ||
            item.subject.toLowerCase().contains(cleanQuery);
      }).toList();
    }

    return filtered;
  }
}
