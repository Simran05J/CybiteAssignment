import '../models/homework_model.dart';

/// Repository interface handling homework data operations.
abstract class HomeworkRepository {
  /// Stream of homework list updates for a class.
  Stream<List<HomeworkModel>> getHomeworkStream(String classId);

  /// Stream of a specific homework assignment's details.
  Stream<HomeworkModel> getHomeworkDetailsStream(String homeworkId);

  /// Toggles the completion state for a student on a specific homework.
  Future<void> toggleHomeworkCompletion(String homeworkId, String uid, bool isCompleted);

  /// Seeds default mock homework tasks if the collection is empty.
  Future<void> seedMockDataIfEmpty(String uid, String classId);
}
