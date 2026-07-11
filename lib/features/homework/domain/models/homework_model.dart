import 'package:cloud_firestore/cloud_firestore.dart';

/// Domain model representing a homework assignment.
class HomeworkModel {
  final String id;
  final String classId;
  final String subject;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime dueDate;
  final String teacher;
  
  /// Uuids of students who have completed this homework.
  final List<String> completedBy;

  // New Details Fields
  final int maxMarks;
  final List<String> instructions;
  final List<String> attachments;
  final String? feedback;

  HomeworkModel({
    required this.id,
    required this.classId,
    required this.subject,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.dueDate,
    required this.teacher,
    required this.completedBy,
    required this.maxMarks,
    required this.instructions,
    required this.attachments,
    this.feedback,
  });

  factory HomeworkModel.fromMap(String id, Map<String, dynamic> map) {
    return HomeworkModel(
      id: id,
      classId: map['classId'] ?? '',
      subject: map['subject'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dueDate: (map['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      teacher: map['teacher'] ?? 'Assigned Teacher',
      completedBy: List<String>.from(map['completedBy'] ?? []),
      maxMarks: map['maxMarks'] ?? 100,
      instructions: List<String>.from(map['instructions'] ?? [
        'Read chapter readings before starting the exercises.',
        'Submit in a clear, single-page or multi-page PDF format.',
        'Show all calculations, graphs, and clean steps.',
        'Ensure neat handwriting and proper question numbering.'
      ]),
      attachments: List<String>.from(map['attachments'] ?? [
        'Chapter_Reference_Reading.pdf',
        'Formula_Cheat_Sheet.pdf'
      ]),
      feedback: map['feedback'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'classId': classId,
      'subject': subject,
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueDate': Timestamp.fromDate(dueDate),
      'teacher': teacher,
      'completedBy': completedBy,
      'maxMarks': maxMarks,
      'instructions': instructions,
      'attachments': attachments,
      'feedback': feedback,
    };
  }

  bool isCompletedBy(String uid) => completedBy.contains(uid);
}
