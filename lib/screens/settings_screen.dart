import 'package:material_ui/material_ui.dart';
import '../services/study_manager.dart';

class SettingsScreen extends StatelessWidget {
  final StudyManager manager;

  const SettingsScreen({super.key, required this.manager});

  @override
  Widget build(BuildContext context) {
    const List<int> goalOptions = [8, 12, 15, 20];
    const List<int> timerOptions = [25, 45, 60];
    final Color accentColor = Theme.of(context).colorScheme.primary;

    return ListenableBuilder(
      listenable: manager,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Appearance Section
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: SwitchListTile(
                    secondary: Icon(
                      manager.isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      color: accentColor,
                    ),
                    title: const Text(
                      'Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Use a darker color palette for night studying',
                    ),
                    value: manager.isDarkMode,
                    onChanged: (bool value) {
                      manager.setDarkMode(value);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Study Goals & Timer Section
                Text(
                  'Study Goals & Timer',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.flag_outlined,
                          color: accentColor,
                        ),
                        title: const Text(
                          'Weekly Study Goal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Target study hours each week'),
                        trailing: DropdownButton<int>(
                          value: manager.weeklyGoalHours,
                          underline: const SizedBox(),
                          items: goalOptions.map((int hours) {
                            return DropdownMenuItem<int>(
                              value: hours,
                              child: Text('$hours hrs'),
                            );
                          }).toList(),
                          onChanged: (int? newValue) {
                            if (newValue != null) {
                              manager.setWeeklyGoalHours(newValue);
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.timer_outlined,
                          color: accentColor,
                        ),
                        title: const Text(
                          'Default Focus Timer',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Preset countdown duration'),
                        trailing: DropdownButton<int>(
                          value: manager.defaultTimerMinutes,
                          underline: const SizedBox(),
                          items: timerOptions.map((int mins) {
                            return DropdownMenuItem<int>(
                              value: mins,
                              child: Text('$mins min'),
                            );
                          }).toList(),
                          onChanged: (int? newValue) {
                            if (newValue != null) {
                              manager.setDefaultTimerMinutes(newValue);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Task Safety Section
                Text(
                  'Task Management',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: SwitchListTile(
                    secondary: Icon(
                      Icons.delete_outline,
                      color: accentColor,
                    ),
                    title: const Text(
                      'Confirm Before Deleting',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Ask for confirmation before removing a task',
                    ),
                    value: manager.confirmBeforeDelete,
                    onChanged: (bool value) {
                      manager.setConfirmBeforeDelete(value);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 4. About App Section
                Text(
                  'About',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: ListTile(
                    leading: Icon(
                      Icons.school_outlined,
                      color: accentColor,
                    ),
                    title: const Text(
                      'Student Study Planner',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Version 1.0.0 • Offline-first academic planner built with Flutter & SQLite',
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Student Study Planner v1.0.0'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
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