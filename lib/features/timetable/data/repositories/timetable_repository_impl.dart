import 'dart:async';
import '../../../../services/firestore_service.dart';
import '../../domain/models/timetable_model.dart';
import '../../domain/repositories/timetable_repository.dart';
import '../datasources/timetable_firestore_datasource.dart';

/// Concrete implementation of [TimetableRepository] streaming data from Cloud Firestore.
class TimetableRepositoryImpl implements TimetableRepository {
  final TimetableFirestoreDatasource _datasource = TimetableFirestoreDatasource();

  @override
  Stream<List<TimetablePeriodModel>> getTimetable(String classId, String dayOfWeek) {
    return _datasource.getTimetableStream(classId, dayOfWeek).map((snapshot) {
      if (snapshot.docs.isEmpty) return [];
      final data = snapshot.docs.first.data();
      final List<dynamic> list = data['periods'] ?? [];
      return list.map((item) => TimetablePeriodModel.fromMap(item)).toList();
    });
  }

  @override
  Future<void> seedMockDataIfEmpty(String uid, String classId) async {
    // Delegate to shared FirestoreService to ensure consistent seeding.
    await FirestoreService.instance.seedMockDataIfEmpty(uid, classId: classId);
  }
}
