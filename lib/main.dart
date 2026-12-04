import 'package:material_ui/material_ui.dart';
import 'services/study_manager.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StudentStudyPlannerApp());
}

class StudentStudyPlannerApp extends StatefulWidget {
  const StudentStudyPlannerApp({super.key});

  @override
  State<StudentStudyPlannerApp> createState() => _StudentStudyPlannerAppState();
}

class _StudentStudyPlannerAppState extends State<StudentStudyPlannerApp> {
  final StudyManager _manager = StudyManager();

  @override
  void initState() {
    super.initState();
    _manager.loadInitialData();
  }

  @override
  void dispose() {
    _manager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _manager,
      builder: (context, _) {
        return MaterialApp(
          title: 'Student Study Planner',
          debugShowCheckedModeBanner: false,
          themeMode: _manager.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: _buildHomeScreen(),
        );
      },
    );
  }

  Widget _buildHomeScreen() {
    if (_manager.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading your study plan...'),
            ],
          ),
        ),
      );
    }

    if (_manager.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 56, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  _manager.errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _manager.loadInitialData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MainNavigationScreen(manager: _manager);
  }
}