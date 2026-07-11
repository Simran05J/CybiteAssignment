import 'package:flutter/material.dart';
import 'dart:async';
import '../../domain/models/homework_model.dart';
import '../../domain/services/homework_service.dart';

/// Controller managing UI state, search/filters, and subscriptions for the Homework Screen.
class HomeworkController extends ChangeNotifier {
  final HomeworkService _service = HomeworkService();
  final String classId;
  final String studentUid;

  StreamSubscription<List<HomeworkModel>>? _subscription;
  List<HomeworkModel> _allHomework = [];
  bool _isLoading = true;
  String _errorMessage = '';

  // UI Filter States
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'pending', 'completed'
  String _selectedSubject = 'All';

  HomeworkController({
    required this.classId,
    required this.studentUid,
  }) {
    _initStream();
  }

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;
  String get selectedSubject => _selectedSubject;

  List<HomeworkModel> get allHomework => _allHomework;

  /// Initializes the real-time stream subscription.
  void _initStream() {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    _subscription?.cancel();
    _subscription = _service.getHomeworkStream(classId).listen(
      (homeworkList) {
        _allHomework = homeworkList;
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

  /// Refreshes the stream (used by Pull-to-refresh).
  Future<void> refresh() async {
    _initStream();
    // Simulate minor delay for pull-to-refresh feel
    await Future.delayed(const Duration(milliseconds: 800));
  }

  // ── Getters for UI metrics ──────────────────────────────────────────────────

  int get totalCount => _allHomework.length;
  
  int get pendingCount => _allHomework.where((h) => !h.isCompletedBy(studentUid)).length;
  
  int get completedCount => _allHomework.where((h) => h.isCompletedBy(studentUid)).length;

  /// Returns the dynamically filtered list of homework assignments.
  List<HomeworkModel> get filteredHomework {
    return _service.filterAndSearchHomework(
      list: _allHomework,
      query: _searchQuery,
      statusFilter: _statusFilter,
      uid: studentUid,
      subjectFilter: _selectedSubject == 'All' ? null : _selectedSubject,
    );
  }

  /// Extracts unique subject names from the active list for the filter chip options.
  List<String> get availableSubjects {
    final Set<String> subjects = {'All'};
    for (final item in _allHomework) {
      subjects.add(item.subject);
    }
    final List<String> sorted = subjects.toList();
    // Sort, but keep 'All' at index 0
    sorted.sort((a, b) {
      if (a == 'All') return -1;
      if (b == 'All') return 1;
      return a.compareTo(b);
    });
    return sorted;
  }

  // ── Setters and Action Methods ──────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setSelectedSubject(String subject) {
    _selectedSubject = subject;
    notifyListeners();
  }

  /// Toggles completion status of a homework assignment.
  Future<void> toggleHomeworkCompletion(String homeworkId, bool isCompleted) async {
    try {
      await _service.toggleHomeworkCompletion(homeworkId, studentUid, isCompleted);
    } catch (e) {
      debugPrint('[HomeworkController] Error toggling completion: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
