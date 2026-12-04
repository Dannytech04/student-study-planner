import 'package:material_ui/material_ui.dart';
import '../models/study_task.dart';
import '../services/study_manager.dart';
import '../utils/study_time_helper.dart';

class AddTaskScreen extends StatefulWidget {
  final StudyManager manager;
  final StudyTask? existingTask;

  const AddTaskScreen({
    super.key,
    required this.manager,
    this.existingTask,
  });

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _minutesController;
  late TextEditingController _notesController;

  late String _taskType;
  late String _priority;
  late DateTime _dueDate;
  late String _selectedSubject;

  final List<String> _subjects = [
    'Computer Science',
    'Basic Chemistry',
    'Nuclear Engineering',
    'Geochemistry',
    'Mathematics',
    'General Studies',
  ];

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _minutesController = TextEditingController(
      text: (task?.targetMinutes ?? widget.manager.defaultTimerMinutes)
          .toString(),
    );
    _notesController = TextEditingController(text: task?.notes ?? '');
    _taskType = task?.type ?? 'Study';
    _priority = task?.priority ?? 'Medium';
    _dueDate = task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _selectedSubject = task?.subject ?? _subjects.first;
    if (!_subjects.contains(_selectedSubject)) {
      _subjects.insert(0, _selectedSubject);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _minutesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final String title = _titleController.text.trim();
      final int minutes = int.parse(_minutesController.text.trim());
      final String notes = _notesController.text.trim();

      if (_isEditing) {
        final updated = widget.existingTask!.copyWith(
          title: title,
          subject: _selectedSubject,
          type: _taskType,
          priority: _priority,
          dueDate: _dueDate,
          targetMinutes: minutes,
          notes: notes,
        );
        widget.manager.updateTask(updated);
      } else {
        widget.manager.addTask(
          StudyTask(
            title: title,
            subject: _selectedSubject,
            type: _taskType,
            priority: _priority,
            dueDate: _dueDate,
            targetMinutes: minutes,
            notes: notes,
          ),
        );
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Updated "$title"' : 'Added "$title"',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Study Task' : 'Add Study Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Task Type',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'Study',
                    label: Text('Study'),
                    icon: Icon(Icons.menu_book_outlined, size: 18),
                  ),
                  ButtonSegment<String>(
                    value: 'Assignment',
                    label: Text('Assignment'),
                    icon: Icon(Icons.assignment_outlined, size: 18),
                  ),
                  ButtonSegment<String>(
                    value: 'Exam',
                    label: Text('Exam'),
                    icon: Icon(Icons.event_available_outlined, size: 18),
                  ),
                ],
                selected: {_taskType},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _taskType = newSelection.first;
                  });
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText:
                      _taskType == 'Exam' ? 'Exam Title' : 'Task Description',
                  hintText: _taskType == 'Exam'
                      ? 'e.g., Basic Chemistry Mid-Semester'
                      : 'e.g., Solve 5 Recursion Problems',
                  prefixIcon: const Icon(Icons.edit_note_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedSubject,
                decoration: const InputDecoration(
                  labelText: 'Subject / Course',
                  prefixIcon: Icon(Icons.school_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _subjects.map((String subject) {
                  return DropdownMenuItem<String>(
                    value: subject,
                    child: Text(subject),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedSubject = newValue;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Priority Level',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(value: 'Low', label: Text('Low')),
                  ButtonSegment<String>(value: 'Medium', label: Text('Medium')),
                  ButtonSegment<String>(value: 'High', label: Text('High')),
                ],
                selected: {_priority},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _priority = newSelection.first;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Study Duration (Minutes)',
                  hintText: 'e.g., 45',
                  prefixIcon: Icon(Icons.timer_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  return StudyManager.validateTaskInput(
                    title: 'valid',
                    minutesText: value ?? '',
                  );
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(4),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: _taskType == 'Exam' ? 'Exam Date' : 'Due Date',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        StudyTimeHelper.formatDate(_dueDate),
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        'Change',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Topics, chapters, or room number...',
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.check),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    _isEditing ? 'Update Task' : 'Save Task',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}