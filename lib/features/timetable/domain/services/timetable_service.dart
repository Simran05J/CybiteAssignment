import 'dart:async';
import '../../domain/models/timetable_model.dart';
import '../../domain/repositories/timetable_repository.dart';
import '../../data/repositories/timetable_repository_impl.dart';

/// Business service layer handling timetable logistics.
class TimetableService {
  final TimetableRepository _repository = TimetableRepositoryImpl();

  /// Streams timetable periods for a specific class section and weekday.
  Stream<List<TimetablePeriodModel>> getTimetable(String classId, String dayOfWeek) {
    return _repository.getTimetable(classId, dayOfWeek);
  }

  /// Seeds default mock timetable entries if database is empty.
  Future<void> seedMockDataIfEmpty(String uid, String classId) async {
    await _repository.seedMockDataIfEmpty(uid, classId);
  }
}
