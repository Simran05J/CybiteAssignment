import '../models/timetable_model.dart';

/// Repository interface handling daily timetable queries and seeding actions.
abstract class TimetableRepository {
  /// Streams timetable period models for a class section and weekday.
  Stream<List<TimetablePeriodModel>> getTimetable(String classId, String dayOfWeek);

  /// Seeds default mock timetable periods if collection is blank.
  Future<void> seedMockDataIfEmpty(String uid, String classId);
}
