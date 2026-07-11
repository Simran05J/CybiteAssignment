import 'package:cloud_firestore/cloud_firestore.dart';

/// Direct Firestore datasource for managing the `homework/` collection.
class HomeworkFirestoreDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Streams homework assignments for the student's class, ordered by due date.
  ///
  /// This query requires a Firestore composite index on:
  /// Collection: 'homework', classId: ASC, dueDate: ASC
  Stream<QuerySnapshot<Map<String, dynamic>>> getHomeworkStream(String classId) {
    return _firestore
        .collection('homework')
        .where('classId', isEqualTo: classId)
        .orderBy('dueDate', descending: false)
        .snapshots();
  }

  /// Streams changes to a single homework document.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getHomeworkDocumentStream(String homeworkId) {
    return _firestore.collection('homework').doc(homeworkId).snapshots();
  }

  /// Adds or removes the student's UID from the completedBy array of a homework.
  Future<void> toggleHomeworkCompletion(
    String homeworkId,
    String studentUid,
    bool isCompleted,
  ) async {
    final docRef = _firestore.collection('homework').doc(homeworkId);
    if (isCompleted) {
      await docRef.update({
        'completedBy': FieldValue.arrayUnion([studentUid]),
      });
    } else {
      await docRef.update({
        'completedBy': FieldValue.arrayRemove([studentUid]),
      });
    }
  }

  /// Checks if homework records exist.
  Future<bool> isHomeworkEmpty() async {
    final snap = await _firestore.collection('homework').limit(1).get();
    return snap.docs.isEmpty;
  }
}
