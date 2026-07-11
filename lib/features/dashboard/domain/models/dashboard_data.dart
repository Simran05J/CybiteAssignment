import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../homework/domain/models/homework_model.dart';
import '../../../timetable/domain/models/timetable_model.dart';

/// Student user profile model.
class StudentProfile {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String role;
  final String classId;
  final String rollNumber;
  final String admissionNumber;
  final bool isVerified;

  StudentProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.role,
    required this.classId,
    required this.rollNumber,
    required this.admissionNumber,
    required this.isVerified,
  });

  factory StudentProfile.fromMap(Map<String, dynamic> map) {
    return StudentProfile(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      role: map['role'] ?? 'student',
      classId: map['classId'] ?? '10-A', // Default fallback class
      rollNumber: map['rollNumber'] ?? '18',
      admissionNumber: map['admissionNumber'] ?? 'RIS-2026-0042',
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': role,
      'classId': classId,
      'rollNumber': rollNumber,
      'admissionNumber': admissionNumber,
      'isVerified': isVerified,
    };
  }
}

/// Student attendance summary metrics.
class AttendanceSummary {
  final String uid;
  final int presentCount;
  final int absentCount;
  final int totalCount;
  final double percentage;

  AttendanceSummary({
    required this.uid,
    required this.presentCount,
    required this.absentCount,
    required this.totalCount,
    required this.percentage,
  });

  factory AttendanceSummary.fromMap(String uid, Map<String, dynamic> map) {
    final int present = map['presentCount'] ?? 0;
    final int absent = map['absentCount'] ?? 0;
    final int total = map['totalCount'] ?? (present + absent);
    final double pct = total > 0 ? (present / total) * 100 : 0.0;
    return AttendanceSummary(
      uid: uid,
      presentCount: present,
      absentCount: absent,
      totalCount: total,
      percentage: map['percentage']?.toDouble() ?? pct,
    );
  }

  factory AttendanceSummary.empty(String uid) {
    return AttendanceSummary(
      uid: uid,
      presentCount: 0,
      absentCount: 0,
      totalCount: 0,
      percentage: 0.0,
    );
  }
}

typedef TimetablePeriod = TimetablePeriodModel;

typedef HomeworkItem = HomeworkModel;

/// School-wide or class-specific broadcast news and event details.
class AnnouncementItem {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String author;
  final String category;
  final String? targetClassId;
  final String? imageUrl;

  AnnouncementItem({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.author,
    required this.category,
    this.targetClassId,
    this.imageUrl,
  });

  factory AnnouncementItem.fromMap(String id, Map<String, dynamic> map) {
    return AnnouncementItem(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      author: map['author'] ?? 'RIS ERP',
      category: map['category'] ?? 'General',
      targetClassId: map['targetClassId'],
      imageUrl: map['imageUrl'],
    );
  }
}
