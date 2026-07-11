import 'package:cloud_firestore/cloud_firestore.dart';

/// Direct Firestore datasource for fetching classroom timetable sheets.
class TimetableFirestoreDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Streams timetable periods for a specific class on a specific weekday.
  Stream<QuerySnapshot<Map<String, dynamic>>> getTimetableStream(String classId, String dayOfWeek) {
    return _firestore
        .collection('timetable')
        .where('classId', isEqualTo: classId)
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .snapshots();
  }

  /// Checks if timetable records exist.
  Future<bool> isTimetableEmpty() async {
    final snap = await _firestore.collection('timetable').limit(1).get();
    return snap.docs.isEmpty;
  }
}
