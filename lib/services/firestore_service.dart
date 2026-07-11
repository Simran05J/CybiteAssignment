import 'package:cloud_firestore/cloud_firestore.dart';

/// Service to handle raw Cloud Firestore queries, updates, and mock database seeding.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Streams ────────────────────────────────────────────────────────────────

  /// Real-time stream of the current student's user profile document.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getStudentProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  /// Real-time stream of the student's attendance summary document.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getAttendanceSummaryStream(String uid) {
    return _firestore.collection('attendance').doc(uid).snapshots();
  }

  /// Real-time stream of today's timetable periods for the student's class.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getTimetableStream(
    String classId,
    String dayOfWeek,
  ) {
    final docId = '${classId}_$dayOfWeek';
    return _firestore.collection('timetable').doc(docId).snapshots();
  }

  /// Real-time stream of homework assignments for the student's class.
  Stream<QuerySnapshot<Map<String, dynamic>>> getHomeworkStream(String classId) {
    return _firestore
        .collection('homework')
        .where('classId', isEqualTo: classId)
        .orderBy('dueDate', descending: false)
        .snapshots();
  }

  /// Real-time stream of active school announcements.
  Stream<QuerySnapshot<Map<String, dynamic>>> getAnnouncementsStream() {
    return _firestore
        .collection('announcements')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // ── Mutations ──────────────────────────────────────────────────────────────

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

  // ── Database Seeding ───────────────────────────────────────────────────────

  /// Seeds mock data in Firestore for the given student UID and classId if empty.
  Future<void> seedMockDataIfEmpty(String uid, {String classId = '10-A'}) async {
    try {
      // 1. Verify and update user document to make sure it contains classId
      final userDocRef = _firestore.collection('users').doc(uid);
      final userSnap = await userDocRef.get();
      if (userSnap.exists) {
        final data = userSnap.data();
        if (data != null && (!data.containsKey('classId') || data['classId'] == '')) {
          await userDocRef.update({
            'classId': classId,
            'rollNumber': '18',
            'admissionNumber': 'RIS-2026-0042',
          });
          print('[FirestoreService] Updated user profile with classId, rollNumber, admissionNumber');
        }
      }

      // 2. Check and seed Attendance
      final attendanceDocRef = _firestore.collection('attendance').doc(uid);
      final attendanceSnap = await attendanceDocRef.get();
      final bool needsDetails = !attendanceSnap.exists || 
          (attendanceSnap.data() != null && !attendanceSnap.data()!.containsKey('history'));

      if (needsDetails) {
        await attendanceDocRef.set({
          'uid': uid,
          'presentCount': 26,
          'absentCount': 4,
          'totalCount': 30,
          'percentage': 86.7,
          'history': {
            '2026-06-01': 'present', '2026-06-02': 'present', '2026-06-03': 'present', '2026-06-04': 'present', '2026-06-05': 'present',
            '2026-06-06': 'holiday', '2026-06-07': 'holiday',
            '2026-06-08': 'present', '2026-06-09': 'present', '2026-06-10': 'present', '2026-06-11': 'present', '2026-06-12': 'present',
            '2026-06-13': 'holiday', '2026-06-14': 'holiday',
            '2026-06-15': 'absent', '2026-06-16': 'present', '2026-06-17': 'present', '2026-06-18': 'present', '2026-06-19': 'present',
            '2026-06-20': 'holiday', '2026-06-21': 'holiday',
            '2026-06-22': 'present', '2026-06-23': 'present', '2026-06-24': 'present', '2026-06-25': 'present', '2026-06-26': 'absent',
            '2026-06-27': 'holiday', '2026-06-28': 'holiday',
            '2026-06-29': 'present', '2026-06-30': 'present',
            '2026-07-01': 'present', '2026-07-02': 'present', '2026-07-03': 'absent', '2026-07-04': 'holiday', '2026-07-05': 'holiday',
            '2026-07-06': 'present', '2026-07-07': 'present', '2026-07-08': 'absent', '2026-07-09': 'present', '2026-07-10': 'present'
          },
          'subjectWise': {
            'Mathematics': {
              'presentCount': 10,
              'totalCount': 11,
              'percentage': 90.9
            },
            'Science (Physics)': {
              'presentCount': 9,
              'totalCount': 10,
              'percentage': 90.0
            },
            'English Lit.': {
              'presentCount': 12,
              'totalCount': 12,
              'percentage': 100.0
            },
            'History & Civics': {
              'presentCount': 6,
              'totalCount': 8,
              'percentage': 75.0
            },
            'Computer Science': {
              'presentCount': 5,
              'totalCount': 5,
              'percentage': 100.0
            }
          }
        }, SetOptions(merge: true));
        print('[FirestoreService] Seeded detailed attendance logs for student: $uid');
      }

      // 3. Check and seed Announcements
      final announcementsColl = _firestore.collection('announcements');
      final announcementsSnap = await announcementsColl.limit(1).get();
      if (announcementsSnap.docs.isEmpty) {
        final now = DateTime.now();
        final dummyAnnouncements = [
          {
            'title': 'Annual Sports Meet 2026',
            'content': 'The Annual Athletic Championship will be held next week from July 18th to July 20th. Registrations for track events are open at the sports office. Get ready to show your Ryan spirit!',
            'date': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
            'author': 'Principal Office',
            'category': 'Sports',
          },
          {
            'title': 'Term 1 Exam Schedule Released',
            'content': 'The date sheet and syllabus outline for the upcoming Term 1 examinations have been uploaded to the Academics portal. Exams commence from August 5th, 2026. Please prepare accordingly.',
            'date': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
            'author': 'Academic Coordinator',
            'category': 'Academics',
          },
          {
            'title': 'Ryan Leadership Summit 2026',
            'content': 'Selected student representatives will participate in the National Inter-School Leadership Conference in New Delhi next month. Congratulations to all selected student council members.',
            'date': Timestamp.fromDate(now.subtract(const Duration(days: 5))),
            'author': 'Student Council Coordinator',
            'category': 'General',
          },
        ];

        for (final item in dummyAnnouncements) {
          await announcementsColl.add(item);
        }
        print('[FirestoreService] Seeded announcements successfully.');
      }

      // 4. Check and seed Timetable
      final timetableColl = _firestore.collection('timetable');
      // Seed Monday to Friday
      final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      for (final day in days) {
        final docId = '${classId}_$day';
        final daySnap = await timetableColl.doc(docId).get();
        if (!daySnap.exists) {
          // If it is a weekend, we can seed no classes or a special schedule
          final isWeekend = day == 'Sunday';
          final List<Map<String, dynamic>> periods = isWeekend
              ? []
              : [
                  {
                    'periodNumber': 1,
                    'subject': 'Mathematics',
                    'teacher': 'Mr. R.K. Gupta',
                    'startTime': '08:30 AM',
                    'endTime': '09:15 AM',
                    'room': 'Room 102',
                  },
                  {
                    'periodNumber': 2,
                    'subject': 'English Lit.',
                    'teacher': 'Mrs. Sheela Sen',
                    'startTime': '09:15 AM',
                    'endTime': '10:00 AM',
                    'room': 'Room 102',
                  },
                  {
                    'periodNumber': 3,
                    'subject': 'Science (Physics)',
                    'teacher': 'Dr. Alok Verma',
                    'startTime': '10:00 AM',
                    'endTime': '10:45 AM',
                    'room': 'Physics Lab',
                  },
                  {
                    'periodNumber': 4,
                    'subject': 'History & Civics',
                    'teacher': 'Mrs. Promila Mehta',
                    'startTime': '11:00 AM',
                    'endTime': '11:45 AM',
                    'room': 'Room 102',
                  },
                  {
                    'periodNumber': 5,
                    'subject': 'Computer Science',
                    'teacher': 'Mr. Amit Pathak',
                    'startTime': '11:45 AM',
                    'endTime': '12:30 PM',
                    'room': 'Computer Lab 2',
                  },
                  {
                    'periodNumber': 6,
                    'subject': 'Physical Education',
                    'teacher': 'Coach Jaspreet Singh',
                    'startTime': '01:00 PM',
                    'endTime': '01:45 PM',
                    'room': 'Playground',
                  },
                ];

          await timetableColl.doc(docId).set({
            'classId': classId,
            'dayOfWeek': day,
            'periods': periods,
          });
        }
      }
      print('[FirestoreService] Seeded weekly timetable for class $classId');

      // 5. Check and seed Homework
      final homeworkColl = _firestore.collection('homework');
      final homeworkSnap = await homeworkColl.limit(1).get();
      if (homeworkSnap.docs.isEmpty) {
        final now = DateTime.now();
        final dummyHomework = [
          {
            'classId': classId,
            'subject': 'Mathematics',
            'title': 'Quadratic Equations Exercise 4.2',
            'description': 'Solve questions 1 to 10 in the home assignment copy. Show neat steps for factorization and discriminant checks.',
            'dueDate': Timestamp.fromDate(now.add(const Duration(days: 1))),
            'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
            'teacher': 'Mr. R.K. Gupta',
            'completedBy': <String>[],
          },
          {
            'classId': classId,
            'subject': 'Science (Physics)',
            'title': 'Laws of Motion Problems',
            'description': 'Solve problems 5, 8, 12, and 15 from Chapter 3 end-text exercises. Focus on Free Body Diagrams.',
            'dueDate': Timestamp.fromDate(now.add(const Duration(days: 2))),
            'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 2))),
            'teacher': 'Dr. Alok Verma',
            'completedBy': <String>[],
          },
          {
            'classId': classId,
            'subject': 'English Literature',
            'title': 'Merchant of Venice Act III Summary',
            'description': 'Write a 300-word critical analysis/character sketch of Shylock based on Act 3 Scene 1.',
            'dueDate': Timestamp.fromDate(now.add(const Duration(days: 3))),
            'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
            'teacher': 'Mrs. Sheela Sen',
            'completedBy': <String>[uid], // Pre-marked as completed by this student to test toggle state
          },
          {
            'classId': classId,
            'subject': 'History & Civics',
            'title': 'Civics: The Judiciary Project',
            'description': 'Create a brief comparison table between the powers of the Supreme Court and High Courts in India.',
            'dueDate': Timestamp.fromDate(now.add(const Duration(days: 5))),
            'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
            'teacher': 'Mrs. Promila Mehta',
            'completedBy': <String>[],
          },
        ];

        for (final item in dummyHomework) {
          await homeworkColl.add(item);
        }
        print('[FirestoreService] Seeded homework tasks successfully.');
      }
    } catch (e, stackTrace) {
      print('[FirestoreService] ERROR during seeding: $e');
      print(stackTrace);
    }
  }
}
