import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../services/firestore_service.dart';
import '../../domain/models/attendance_model.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_firestore_datasource.dart';

/// Concrete implementation of [AttendanceRepository] fetching real-time data from Firestore.
class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceFirestoreDatasource _datasource = AttendanceFirestoreDatasource();

  @override
  Stream<AttendanceModel> getAttendance(String uid) {
    return _datasource.getAttendanceStream(uid).map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return AttendanceModel.empty(uid);
      }
      return AttendanceModel.fromMap(uid, snapshot.data()!);
    });
  }

  @override
  Future<void> saveAttendance(AttendanceModel attendance) async {
    await _datasource.saveAttendance(attendance.uid, attendance.toMap());
  }

  @override
  Future<void> seedMockDataIfEmpty(String uid) async {
    // Rely on the central FirestoreService seeding logic to populate the attendance document.
    await FirestoreService.instance.seedMockDataIfEmpty(uid);
  }
}
