import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_study_planner/models/study_task.dart';
import 'package:student_study_planner/services/study_manager.dart';
import 'package:student_study_planner/utils/study_time_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Task Management & Filtering Tests', () {
    test('Adds, completes, and filters tasks accurately', () async {
      final manager = StudyManager(
        useDatabase: false,
        seedInitialData: false,
      );

      await manager.addTask(
        StudyTask(
          title: 'Recursion Drills',
          subject: 'Computer Science',
          type: 'Study',
          priority: 'High',
          dueDate: DateTime(2026, 12, 4),
          targetMinutes: 45,
        ),
      );
      await manager.addTask(
        StudyTask(
          title: 'Chemistry Mid-Semester',
          subject: 'Basic Chemistry',
          type: 'Exam',
          priority: 'High',
          dueDate: DateTime(2026, 12, 8),
          targetMinutes: 120,
        ),
      );

      expect(manager.allTasks.length, 2);
      expect(manager.pendingTasks.length, 2);
      expect(manager.filterTasks('Exams').length, 1);

      final firstTask = manager.allTasks.first;
      await manager.toggleTaskCompletion(firstTask.id!);

      expect(manager.pendingTasks.length, 1);
      expect(manager.filterTasks('Completed').length, 1);
    });

    test('Updates and deletes tasks cleanly', () async {
      final manager = StudyManager(
        useDatabase: false,
        seedInitialData: false,
      );

      await manager.addTask(
        StudyTask(
          title: 'Draft Lab Report',
          subject: 'Basic Chemistry',
          type: 'Assignment',
          priority: 'Medium',
          dueDate: DateTime(2026, 12, 6),
          targetMinutes: 60,
        ),
      );

      final created = manager.allTasks.first;
      await manager.updateTask(
        created.copyWith(title: 'Final Lab Report', targetMinutes: 90),
      );
      expect(manager.allTasks.first.title, 'Final Lab Report');
      expect(manager.allTasks.first.targetMinutes, 90);

      await manager.deleteTask(created.id!);
      expect(manager.allTasks, isEmpty);
    });
  });

  group('Study Sessions, Countdowns & Validation Tests', () {
    test('Logs study minutes and calculates weekly goal progress', () async {
      final manager = StudyManager(
        useDatabase: false,
        seedInitialData: false,
      );
      await manager.setWeeklyGoalHours(10);

      await manager.logStudySession('Computer Science', 180); // 3.0 hrs
      await manager.logStudySession('Basic Chemistry', 120); // 2.0 hrs

      expect(manager.totalLoggedMinutes, 300);
      expect(manager.totalLoggedHours, 5.0);
      expect(manager.weeklyGoalProgress, 0.5);
      expect(manager.subjectBreakdown['Computer Science'], 180);
    });

    test('Calculates exam countdowns and serializes StudyTask maps', () {
      final DateTime today = DateTime(2026, 12, 3);
      final DateTime examDay = DateTime(2026, 12, 8);

      expect(StudyTimeHelper.daysUntil(examDay, referenceDate: today), 5);
      expect(
        StudyTimeHelper.countdownLabel(examDay, referenceDate: today),
        '5 days remaining',
      );
      expect(
        StudyTimeHelper.shortBadgeCountdown(examDay, referenceDate: today),
        '5d',
      );

      final task = StudyTask(
        id: 12,
        title: 'Geochemistry Quiz',
        subject: 'Geochemistry',
        type: 'Exam',
        priority: 'High',
        dueDate: examDay,
        targetMinutes: 60,
        notes: 'Focus on biomarkers',
      );
      final restored = StudyTask.fromMap(task.toMap());
      expect(restored.id, 12);
      expect(restored.title, 'Geochemistry Quiz');
      expect(restored.subject, 'Geochemistry');
      expect(restored.type, 'Exam');
      expect(restored.priority, 'High');
      expect(restored.dueDate, examDay);
      expect(restored.targetMinutes, 60);
      expect(restored.notes, 'Focus on biomarkers');
    });
  });
}