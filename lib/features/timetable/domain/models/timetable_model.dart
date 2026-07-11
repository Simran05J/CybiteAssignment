import 'package:flutter/material.dart';

/// Represents a single class period session within the timetable.
class TimetablePeriodModel {
  final int periodNumber;
  final String subject;
  final String teacher;
  final String startTime;
  final String endTime;
  final String room;

  TimetablePeriodModel({
    required this.periodNumber,
    required this.subject,
    required this.teacher,
    required this.startTime,
    required this.endTime,
    required this.room,
  });

  factory TimetablePeriodModel.fromMap(Map<String, dynamic> map) {
    return TimetablePeriodModel(
      periodNumber: map['periodNumber'] ?? 0,
      subject: map['subject'] ?? '',
      teacher: map['teacher'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      room: map['room'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'periodNumber': periodNumber,
      'subject': subject,
      'teacher': teacher,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
    };
  }

  /// Calculates the duration of the period in minutes.
  int get durationInMinutes {
    final start = _parseTimeString(startTime, DateTime.now());
    final end = _parseTimeString(endTime, DateTime.now());
    return end.difference(start).inMinutes;
  }

  /// Gets the start time as a [DateTime] on a given base date.
  DateTime getStartDateTime(DateTime baseDate) {
    return _parseTimeString(startTime, baseDate);
  }

  /// Gets the end time as a [DateTime] on a given base date.
  DateTime getEndDateTime(DateTime baseDate) {
    return _parseTimeString(endTime, baseDate);
  }

  /// Parses a time string like "08:30 AM" or "12:45 PM" into a DateTime on a base date.
  static DateTime _parseTimeString(String timeStr, DateTime baseDate) {
    try {
      final parts = timeStr.trim().split(' ');
      if (parts.length != 2) return baseDate;

      final timeParts = parts[0].split(':');
      if (timeParts.length != 2) return baseDate;

      int hour = int.parse(timeParts[0]);
      final int minute = int.parse(timeParts[1]);
      final String amPm = parts[1].toUpperCase();

      if (amPm == 'PM' && hour != 12) {
        hour += 12;
      } else if (amPm == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
    } catch (e) {
      debugPrint('[TimetablePeriodModel] Error parsing time string "$timeStr": $e');
      return baseDate;
    }
  }

  /// Determines the status of this period based on current local time and the active weekday selector tab.
  /// Status can be: 'Ongoing', 'Completed', or 'Upcoming'.
  String getStatus(DateTime currentLocalTime, String selectedDayStr) {
    final String currentDayStr = _getWeekdayString(currentLocalTime.weekday);

    // If we are looking at a past day in the week, all classes are Completed.
    // If we are looking at a future day in the week, all classes are Upcoming.
    final dayDiff = _getDayWeight(selectedDayStr) - _getDayWeight(currentDayStr);

    if (dayDiff < 0) {
      return 'Completed';
    } else if (dayDiff > 0) {
      return 'Upcoming';
    }

    // If it is today, determine based on time boundaries
    final start = getStartDateTime(currentLocalTime);
    final end = getEndDateTime(currentLocalTime);

    if (currentLocalTime.isBefore(start)) {
      return 'Upcoming';
    } else if (currentLocalTime.isAfter(end)) {
      return 'Completed';
    } else {
      return 'Ongoing';
    }
  }

  static int _getDayWeight(String day) {
    switch (day.toLowerCase()) {
      case 'monday': return 1;
      case 'tuesday': return 2;
      case 'wednesday': return 3;
      case 'thursday': return 4;
      case 'friday': return 5;
      case 'saturday': return 6;
      case 'sunday': return 7;
      default: return 0;
    }
  }

  static String _getWeekdayString(int weekday) {
    switch (weekday) {
      case DateTime.monday: return 'Monday';
      case DateTime.tuesday: return 'Tuesday';
      case DateTime.wednesday: return 'Wednesday';
      case DateTime.thursday: return 'Thursday';
      case DateTime.friday: return 'Friday';
      case DateTime.saturday: return 'Saturday';
      case DateTime.sunday: return 'Sunday';
      default: return '';
    }
  }
}

/// Represents the daily roster containing all lectures.
class TimetableModel {
  final String classId;
  final String dayOfWeek;
  final List<TimetablePeriodModel> periods;

  TimetableModel({
    required this.classId,
    required this.dayOfWeek,
    required this.periods,
  });

  factory TimetableModel.fromMap(Map<String, dynamic> map) {
    final List<dynamic> periodList = map['periods'] ?? [];
    return TimetableModel(
      classId: map['classId'] ?? '',
      dayOfWeek: map['dayOfWeek'] ?? '',
      periods: periodList.map((item) => TimetablePeriodModel.fromMap(item)).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'classId': classId,
      'dayOfWeek': dayOfWeek,
      'periods': periods.map((p) => p.toMap()).toList(),
    };
  }
}
