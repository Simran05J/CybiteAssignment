import 'package:cloud_firestore/cloud_firestore.dart';

/// Direct Firestore datasource for managing the `attendance/` collection.
class AttendanceFirestoreDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns a real-time stream of the attendance document snapshot for a student.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getAttendanceStream(String uid) {
    return _firestore.collection('attendance').doc(uid).snapshots();
  }

  /// Saves or updates the attendance document for a student.
  Future<void> saveAttendance(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('attendance').doc(uid).set(data, SetOptions(merge: true));
  }

  /// Checks if an attendance document exists for a student.
  Future<bool> attendanceExists(String uid) async {
    final doc = await _firestore.collection('attendance').doc(uid).get();
    return doc.exists;
  }
}
