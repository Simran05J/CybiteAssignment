import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/models/dashboard_data.dart';
import '../../domain/repositories/dashboard_repository.dart';

/// Concrete implementation of [DashboardRepository] that fetches data in real-time from Firestore.
class DashboardRepositoryImpl implements DashboardRepository {
  final FirestoreService _firestoreService = FirestoreService.instance;

  @override
  Stream<StudentProfile> getStudentProfile(String uid) {
    return _firestoreService.getStudentProfileStream(uid).map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('Student profile document does not exist.');
      }
      return StudentProfile.fromMap(snapshot.data()!);
    });
  }

  @override
  Stream<AttendanceSummary> getAttendanceSummary(String uid) {
    return _firestoreService.getAttendanceSummaryStream(uid).map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return AttendanceSummary.empty(uid);
      }
      return AttendanceSummary.fromMap(uid, snapshot.data()!);
    });
  }

  @override
  Stream<List<TimetablePeriod>> getTodayTimetable(String classId, String dayOfWeek) {
    return _firestoreService.getTimetableStream(classId, dayOfWeek).map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return [];
      }
      final data = snapshot.data()!;
      final List<dynamic> periodsRaw = data['periods'] ?? [];
      final List<TimetablePeriod> periods = periodsRaw
          .map((p) => TimetablePeriod.fromMap(Map<String, dynamic>.from(p)))
          .toList();
      // Sort periods by period number just in case
      periods.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
      return periods;
    });
  }

  @override
  Stream<List<HomeworkItem>> getPendingHomework(String classId, String uid) {
    return _firestoreService.getHomeworkStream(classId).map((querySnapshot) {
      final List<HomeworkItem> list = querySnapshot.docs.map((doc) {
        return HomeworkItem.fromMap(doc.id, doc.data());
      }).toList();

      // Filter to keep only the pending homework (where uid is not in completedBy list)
      return list.where((item) => !item.isCompletedBy(uid)).toList();
    });
  }

  @override
  Stream<List<AnnouncementItem>> getAnnouncements(String classId) {
    return _firestoreService.getAnnouncementsStream().map((querySnapshot) {
      final List<AnnouncementItem> allAnnouncements = querySnapshot.docs.map((doc) {
        return AnnouncementItem.fromMap(doc.id, doc.data());
      }).toList();

      // Optionally filter by classId or general (targetClassId == null)
      return allAnnouncements.where((ann) {
        return ann.targetClassId == null || ann.targetClassId == classId;
      }).toList();
    });
  }

  @override
  Future<void> toggleHomeworkCompletion(
    String homeworkId,
    String uid,
    bool isCompleted,
  ) async {
    await _firestoreService.toggleHomeworkCompletion(homeworkId, uid, isCompleted);
  }

  @override
  Future<void> seedMockDataIfEmpty(String uid, {String classId = '10-A'}) async {
    await _firestoreService.seedMockDataIfEmpty(uid, classId: classId);
  }
}
