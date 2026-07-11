/// Model representing attendance metrics for a single subject.
class SubjectAttendance {
  final String subjectName;
  final int presentCount;
  final int totalCount;
  final double percentage;

  SubjectAttendance({
    required this.subjectName,
    required this.presentCount,
    required this.totalCount,
    required this.percentage,
  });

  factory SubjectAttendance.fromMap(String name, Map<String, dynamic> map) {
    final int present = map['presentCount'] ?? 0;
    final int total = map['totalCount'] ?? 0;
    final double pct = total > 0 ? (present / total) * 100 : 0.0;
    return SubjectAttendance(
      subjectName: name,
      presentCount: present,
      totalCount: total,
      percentage: map['percentage']?.toDouble() ?? pct,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'presentCount': presentCount,
      'totalCount': totalCount,
      'percentage': percentage,
    };
  }
}

/// Core domain model representing all attendance records for a student.
class AttendanceModel {
  final String uid;
  final int presentCount;
  final int absentCount;
  final int totalCount;
  final double percentage;
  
  /// Date string map of format 'YYYY-MM-DD' pointing to status: 'present', 'absent', 'holiday'
  final Map<String, String> history;
  
  /// Map of subject names to their subject attendance details
  final Map<String, SubjectAttendance> subjectWise;

  AttendanceModel({
    required this.uid,
    required this.presentCount,
    required this.absentCount,
    required this.totalCount,
    required this.percentage,
    required this.history,
    required this.subjectWise,
  });

  factory AttendanceModel.fromMap(String uid, Map<String, dynamic> map) {
    final int present = map['presentCount'] ?? 0;
    final int absent = map['absentCount'] ?? 0;
    final int total = map['totalCount'] ?? (present + absent);
    final double pct = total > 0 ? (present / total) * 100 : 0.0;

    // Parse history
    final Map<String, dynamic> historyRaw = map['history'] ?? {};
    final Map<String, String> parsedHistory = historyRaw.map(
      (k, v) => MapEntry(k, v.toString()),
    );

    // Parse subject-wise
    final Map<String, dynamic> subjectWiseRaw = map['subjectWise'] ?? {};
    final Map<String, SubjectAttendance> parsedSubjectWise = subjectWiseRaw.map(
      (k, v) => MapEntry(k, SubjectAttendance.fromMap(k, Map<String, dynamic>.from(v))),
    );

    return AttendanceModel(
      uid: uid,
      presentCount: present,
      absentCount: absent,
      totalCount: total,
      percentage: map['percentage']?.toDouble() ?? pct,
      history: parsedHistory,
      subjectWise: parsedSubjectWise,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'presentCount': presentCount,
      'absentCount': absentCount,
      'totalCount': totalCount,
      'percentage': percentage,
      'history': history,
      'subjectWise': subjectWise.map((k, v) => MapEntry(k, v.toMap())),
    };
  }

  factory AttendanceModel.empty(String uid) {
    return AttendanceModel(
      uid: uid,
      presentCount: 0,
      absentCount: 0,
      totalCount: 0,
      percentage: 0.0,
      history: {},
      subjectWise: {},
    );
  }
}
