import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/study_manager.dart';
import '../utils/study_time_helper.dart';

class FocusTimerScreen extends StatefulWidget {
  final StudyManager manager;

  const FocusTimerScreen({super.key, required this.manager});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  final List<String> _subjects = [
    'Computer Science',
    'Basic Chemistry',
    'Nuclear Engineering',
    'Geochemistry',
    'Mathematics',
    'General Studies',
  ];

  final List<int> _presetMinutes = [25, 45, 60];

  late String _selectedSubject;
  late int _selectedDurationMinutes;
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _selectedSubject = _subjects.first;
    _selectedDurationMinutes = widget.manager.defaultTimerMinutes;
    _remainingSeconds = _selectedDurationMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _totalDurationSeconds => _selectedDurationMinutes * 60;

  double get _timerProgress {
    if (_totalDurationSeconds == 0) return 0.0;
    return _remainingSeconds / _totalDurationSeconds;
  }

  String _formatClock(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _selectedDurationMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() {
        _isRunning = false;
      });
    } else {
      setState(() {
        _isRunning = true;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 1) {
          setState(() {
            _remainingSeconds--;
          });
        } else {
          timer.cancel();
          setState(() {
            _isRunning = false;
            _remainingSeconds = _selectedDurationMinutes * 60;
          });
          _logStudySession(_selectedDurationMinutes);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _selectedDurationMinutes * 60;
    });
  }

  void _logStudySession(int minutes) {
    widget.manager.logStudySession(_selectedSubject, minutes);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logged $minutes mins for $_selectedSubject!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.primary;

    return ListenableBuilder(
      listenable: widget.manager,
      builder: (context, _) {
        final int totalMinutes = widget.manager.totalLoggedMinutes;
        final Map<String, int> breakdown = widget.manager.subjectBreakdown;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Focus Timer & Stats',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSubject,
                          decoration: const InputDecoration(
                            labelText: 'Study Subject',
                            prefixIcon: Icon(Icons.school_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: _subjects.map((String subject) {
                            return DropdownMenuItem<String>(
                              value: subject,
                              child: Text(subject),
                            );
                          }).toList(),
                          onChanged: _isRunning
                              ? null
                              : (String? newValue) {
                                  if (newValue != null) {
                                    setState(() {
                                      _selectedSubject = newValue;
                                    });
                                  }
                                },
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8.0,
                          alignment: WrapAlignment.center,
                          children: _presetMinutes.map((int mins) {
                            return ChoiceChip(
                              label: Text('$mins min'),
                              selected: _selectedDurationMinutes == mins,
                              onSelected: _isRunning
                                  ? null
                                  : (_) => _selectPreset(mins),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: 190,
                          height: 190,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 190,
                                height: 190,
                                child: CircularProgressIndicator(
                                  value: _timerProgress,
                                  strokeWidth: 10,
                                  backgroundColor:
                                      accentColor.withValues(alpha: 0.15),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _formatClock(_remainingSeconds),
                                    style: const TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isRunning ? 'Focusing...' : 'Ready',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _isRunning
                                          ? accentColor
                                          : Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FilledButton.icon(
                              onPressed: _toggleTimer,
                              icon: Icon(
                                _isRunning ? Icons.pause : Icons.play_arrow,
                              ),
                              label: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 12.0,
                                ),
                                child: Text(
                                  _isRunning ? 'Pause' : 'Start Focus',
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: _resetTimer,
                              icon: const Icon(Icons.refresh),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.0),
                                child: Text('Reset'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: _isRunning
                              ? null
                              : () => _logStudySession(_selectedDurationMinutes),
                          icon: const Icon(Icons.add_task, size: 18),
                          label: Text(
                            'Log $_selectedDurationMinutes mins without waiting',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Study Time by Subject',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Total: ${StudyTimeHelper.formatHoursFromMinutes(totalMinutes)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: breakdown.isEmpty
                        ? const Text(
                            'No study sessions logged yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          )
                        : Column(
                            children: breakdown.entries.map((entry) {
                              final String subject = entry.key;
                              final int mins = entry.value;
                              final double ratio =
                                  totalMinutes > 0 ? mins / totalMinutes : 0.0;
                              final int percentage = (ratio * 100).round();

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            subject,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          '${StudyTimeHelper.formatHoursFromMinutes(mins)} ($percentage%)',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 8,
                                        backgroundColor: accentColor.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}