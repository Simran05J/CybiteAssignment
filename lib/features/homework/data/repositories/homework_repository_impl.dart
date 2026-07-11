import 'dart:async';
import '../../../../services/firestore_service.dart';
import '../../domain/models/homework_model.dart';
import '../../domain/repositories/homework_repository.dart';
import '../datasources/homework_firestore_datasource.dart';

/// Concrete implementation of [HomeworkRepository] streaming from Cloud Firestore.
class HomeworkRepositoryImpl implements HomeworkRepository {
  final HomeworkFirestoreDatasource _datasource = HomeworkFirestoreDatasource();

  @override
  Stream<List<HomeworkModel>> getHomeworkStream(String classId) {
    return _datasource.getHomeworkStream(classId).map((snapshot) {
      return snapshot.docs.map((doc) {
        return HomeworkModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  @override
  Stream<HomeworkModel> getHomeworkDetailsStream(String homeworkId) {
    return _datasource.getHomeworkDocumentStream(homeworkId).map((doc) {
      if (!doc.exists) {
        throw Exception('Homework assignment not found');
      }
      return HomeworkModel.fromMap(doc.id, doc.data() ?? {});
    });
  }

  @override
  Future<void> toggleHomeworkCompletion(
    String homeworkId,
    String uid,
    bool isCompleted,
  ) async {
    await _datasource.toggleHomeworkCompletion(homeworkId, uid, isCompleted);
  }

  @override
  Future<void> seedMockDataIfEmpty(String uid, String classId) async {
    // Delegate to the shared FirestoreService to ensure consistent seeding.
    await FirestoreService.instance.seedMockDataIfEmpty(uid, classId: classId);
  }
}
