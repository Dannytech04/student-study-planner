import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_task.dart';
import '../utils/study_time_helper.dart';
import 'database_helper.dart';

class StudyManager extends ChangeNotifier {
  final bool useDatabase;

  final List<StudyTask> _tasks = [];
  final Map<String, int> _subjectMinutes = {};
  int _nextId = 1;

  bool _isLoading = true;
  String? _errorMessage;

  bool _isDarkMode = false;
  int _weeklyGoalHours = 12;
  int _defaultTimerMinutes = 25;
  bool _confirmBeforeDelete = true;

  StudyManager({this.useDatabase = true, bool seedInitialData = false}) {
    if (seedInitialData) {
      _loadStarterSampleData();
    }
  }

  void _loadStarterSampleData() {
    final DateTime now = DateTime.now();
    _tasks.addAll([
      StudyTask(
        id: _nextId++,
        title: 'Recursion & Algorithm Practice',
        subject: 'Computer Science',
        type: 'Study',
        priority: 'High',
        dueDate: now,
        targetMinutes: 45,
        notes: 'Trace base cases and call stack depth',
      ),
      StudyTask(
        id: _nextId++,
        title: 'Reaction Rates Lab Worksheet',
        subject: 'Basic Chemistry',
        type: 'Assignment',
        priority: 'Medium',
        dueDate: now.add(const Duration(days: 1)),
        targetMinutes: 60,
        notes: 'Complete rate law calculations',
      ),
      StudyTask(
        id: _nextId++,
        title: 'Basic Chemistry Mid-Semester',
        subject: 'Basic Chemistry',
        type: 'Exam',
        priority: 'High',
        dueDate: now.add(const Duration(days: 5)),
        targetMinutes: 120,
        notes: 'Kinetics, equilibrium, and thermochemistry',
      ),
    ]);

    _subjectMinutes.addAll({
      'Computer Science': 180,
      'Basic Chemistry': 150,
    });
  }

  // Loading & Error Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Preferences Getters
  bool get isDarkMode => _isDarkMode;
  int get weeklyGoalHours => _weeklyGoalHours;
  int get defaultTimerMinutes => _defaultTimerMinutes;
  bool get confirmBeforeDelete => _confirmBeforeDelete;

  // Load saved preferences, tasks, and study logs on app startup
  Future<void> loadInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _weeklyGoalHours = prefs.getInt('weeklyGoalHours') ?? 12;
      _defaultTimerMinutes = prefs.getInt('defaultTimerMinutes') ?? 25;
      _confirmBeforeDelete = prefs.getBool('confirmBeforeDelete') ?? true;

      if (useDatabase && !kIsWeb) {
        final loadedTasks = await DatabaseHelper.instance.getAllTasks();
        final loadedLogs =
            await DatabaseHelper.instance.getSubjectMinutesTotals();

        _tasks
          ..clear()
          ..addAll(loadedTasks);
        _subjectMinutes
          ..clear()
          ..addAll(loadedLogs);
      }
    } catch (e) {
      _errorMessage = 'Could not load saved study data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  Future<void> setWeeklyGoalHours(int hours) async {
    _weeklyGoalHours = hours;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('weeklyGoalHours', hours);
  }

  Future<void> setDefaultTimerMinutes(int minutes) async {
    _defaultTimerMinutes = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('defaultTimerMinutes', minutes);
  }

  Future<void> setConfirmBeforeDelete(bool value) async {
    _confirmBeforeDelete = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('confirmBeforeDelete', value);
  }

  // Task Queries & Sorting
  int _priorityRank(String priority) {
    switch (priority) {
      case 'High':
        return 0;
      case 'Medium':
        return 1;
      default:
        return 2;
    }
  }

  List<StudyTask> get allTasks {
    final copy = List<StudyTask>.from(_tasks);
    copy.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      final int dateCompare = a.dueDate.compareTo(b.dueDate);
      if (dateCompare != 0) return dateCompare;
      return _priorityRank(a.priority).compareTo(_priorityRank(b.priority));
    });
    return copy;
  }

  List<StudyTask> get pendingTasks {
    return allTasks.where((t) => !t.isCompleted).toList();
  }

  List<StudyTask> get priorityDashboardTasks {
    return pendingTasks.take(4).toList();
  }

  int get highPriorityPendingCount {
    return pendingTasks.where((t) => t.priority == 'High').length;
  }

  StudyTask? get nextUpcomingExam {
    final exams = allTasks
        .where((t) =>
            t.type == 'Exam' &&
            !t.isCompleted &&
            StudyTimeHelper.daysUntil(t.dueDate) >= 0)
        .toList();
    if (exams.isEmpty) return null;
    exams.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return exams.first;
  }

  List<StudyTask> filterTasks(String filter) {
    final sorted = allTasks;
    switch (filter) {
      case 'Pending':
        return sorted.where((t) => !t.isCompleted).toList();
      case 'Completed':
        return sorted.where((t) => t.isCompleted).toList();
      case 'Exams':
        return sorted.where((t) => t.type == 'Exam').toList();
      default:
        return sorted;
    }
  }

  // Study Time Analytics
  int get totalLoggedMinutes {
    return _subjectMinutes.values.fold(0, (sum, mins) => sum + mins);
  }

  double get totalLoggedHours => totalLoggedMinutes / 60.0;

  double get weeklyGoalProgress {
    if (_weeklyGoalHours <= 0) return 0.0;
    final double ratio = totalLoggedHours / _weeklyGoalHours;
    return ratio.clamp(0.0, 1.0);
  }

  Map<String, int> get subjectBreakdown {
    final entries = _subjectMinutes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  Future<void> logStudySession(String subject, int minutes) async {
    if (minutes <= 0) return;
    if (useDatabase && !kIsWeb) {
      await DatabaseHelper.instance.insertStudyLog(subject, minutes);
    }
    _subjectMinutes[subject] = (_subjectMinutes[subject] ?? 0) + minutes;
    notifyListeners();
  }

  // Validation Rule
  static String? validateTaskInput({
    required String title,
    required String minutesText,
  }) {
    if (title.trim().isEmpty) {
      return 'Please enter a title';
    }
    final int? mins = int.tryParse(minutesText.trim());
    if (mins == null || mins <= 0) {
      return 'Enter a valid number greater than 0';
    }
    return null;
  }

  // CRUD Operations
  Future<void> addTask(StudyTask task) async {
    if (useDatabase && !kIsWeb) {
      final savedTask = await DatabaseHelper.instance.insertTask(task);
      _tasks.add(savedTask);
    } else {
      _tasks.add(task.copyWith(id: _nextId++));
    }
    notifyListeners();
  }

  Future<void> updateTask(StudyTask updatedTask) async {
    if (useDatabase && !kIsWeb && updatedTask.id != null) {
      await DatabaseHelper.instance.updateTask(updatedTask);
    }
    final int index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompletion(int id) async {
    final int index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updated =
          _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
      if (useDatabase && !kIsWeb) {
        await DatabaseHelper.instance.updateTask(updated);
      }
      _tasks[index] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    if (useDatabase && !kIsWeb) {
      await DatabaseHelper.instance.deleteTask(id);
    }
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}