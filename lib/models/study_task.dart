import 'package:material_ui/material_ui.dart';

class StudyTask {
  final int? id;
  final String title;
  final String subject;
  final String type; // 'Study', 'Assignment', or 'Exam'
  final String priority; // 'Low', 'Medium', or 'High'
  final DateTime dueDate;
  final int targetMinutes;
  final String notes;
  final bool isCompleted;

  const StudyTask({
    this.id,
    required this.title,
    required this.subject,
    required this.type,
    required this.priority,
    required this.dueDate,
    required this.targetMinutes,
    this.notes = '',
    this.isCompleted = false,
  });

  StudyTask copyWith({
    int? id,
    String? title,
    String? subject,
    String? type,
    String? priority,
    DateTime? dueDate,
    int? targetMinutes,
    String? notes,
    bool? isCompleted,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'subject': subject,
      'type': type,
      'priority': priority,
      'dueDate': dueDate.toIso8601String(),
      'targetMinutes': targetMinutes,
      'notes': notes,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory StudyTask.fromMap(Map<String, dynamic> map) {
    return StudyTask(
      id: map['id'] as int?,
      title: map['title'] as String,
      subject: map['subject'] as String,
      type: map['type'] as String,
      priority: map['priority'] as String,
      dueDate: DateTime.parse(map['dueDate'] as String),
      targetMinutes: map['targetMinutes'] as int,
      notes: (map['notes'] as String?) ?? '',
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
    );
  }

  static Color priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  static IconData subjectIcon(String subject) {
    switch (subject) {
      case 'Computer Science':
        return Icons.code_outlined;
      case 'Basic Chemistry':
        return Icons.science_outlined;
      case 'Nuclear Engineering':
        return Icons.bolt_outlined;
      case 'Geochemistry':
        return Icons.layers_outlined;
      case 'Mathematics':
        return Icons.calculate_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }
}