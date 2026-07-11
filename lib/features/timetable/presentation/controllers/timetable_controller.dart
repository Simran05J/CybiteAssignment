import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/timetable_model.dart';
import '../../domain/services/timetable_service.dart';

/// Controller managing UI state, active weekday selection, stream listeners, and ongoing period refreshes.
class TimetableController extends ChangeNotifier {
  final TimetableService _service = TimetableService();
  final String classId;
  final String studentUid;

  StreamSubscription<List<TimetablePeriodModel>>? _subscription;
  Timer? _localRefreshTimer;

  // UI State Variables
  late String _selectedDay;
  List<TimetablePeriodModel> _periods = [];
  bool _isLoading = true;
  String _errorMessage = '';
  DateTime _currentLocalTime = DateTime.now();

  final List<String> _availableDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  TimetableController({
    required this.classId,
    required this.studentUid,
  }) {
    _selectedDay = _getCurrentWeekdayOrMonday();
    _initStream();
    _startLocalRefreshTimer();
  }

  // Getters
  String get selectedDay => _selectedDay;
  List<TimetablePeriodModel> get periods => _periods;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  DateTime get currentLocalTime => _currentLocalTime;
  List<String> get availableDays => _availableDays;

  /// Initializes the real-time stream subscription for the selected day.
  void _initStream() {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    _subscription?.cancel();
    _subscription = _service.getTimetable(classId, _selectedDay).listen(
      (periodList) {
        // Sort periods by period number just in case
        _periods = List.from(periodList)..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
        _isLoading = false;
        _errorMessage = '';
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Sets up a periodic timer to update time checks every 30 seconds.
  /// This automatically updates the status badges (Ongoing/Upcoming/Completed) without page reload.
  void _startLocalRefreshTimer() {
    _localRefreshTimer?.cancel();
    _localRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _currentLocalTime = DateTime.now();
      notifyListeners();
    });
  }

  /// Selects a different weekday and updates the stream.
  void selectDay(String day) {
    if (_availableDays.contains(day) && _selectedDay != day) {
      _selectedDay = day;
      _initStream();
    }
  }

  /// Refreshes the stream manually (used by pull-to-refresh).
  Future<void> refresh() async {
    _currentLocalTime = DateTime.now();
    _initStream();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  /// Helper to get current weekday name or default to Monday if it's Sunday.
  String _getCurrentWeekdayOrMonday() {
    final now = DateTime.now();
    switch (now.weekday) {
      case DateTime.monday: return 'Monday';
      case DateTime.tuesday: return 'Tuesday';
      case DateTime.wednesday: return 'Wednesday';
      case DateTime.thursday: return 'Thursday';
      case DateTime.friday: return 'Friday';
      case DateTime.saturday: return 'Saturday';
      default: return 'Monday'; // Default to Monday on Sundays
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _localRefreshTimer?.cancel();
    super.dispose();
  }
}
