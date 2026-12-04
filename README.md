# Student Study Planner

An offline-first Android study planning and focus-tracking application built with **Flutter** and **Dart** to organize coursework deadlines, track exam countdowns, and log timed study sessions.

---

## 1. Problem Statement
Students balancing multiple courses, assignments, lab reports, and exam dates often lose track of upcoming deadlines or lack visibility into how much focused time they spend per subject. **Student Study Planner** provides a fast, private, offline mobile workspace to manage study tasks, count down to exams, and monitor study progress.

## 2. Main Features
- **Academic Dashboard:** Displays a live countdown banner for the nearest upcoming exam, weekly study hours against a customizable target, pending task counts, and top priority items.
- **Task & Exam Creation / Editing:** Create or edit **Study**, **Assignment**, and **Exam** items with course/subject tags, priority levels (**Low**, **Medium**, **High**), due/exam dates, target study minutes, and optional notes.
- **Tasks & Schedule Management:** Filter tasks by **All**, **Pending**, **Completed**, or **Exams**, check off completed items, and edit or delete tasks (with optional confirmation dialogs).
- **Focus Timer & Subject Analytics:** Run preset countdown sessions (**25**, **45**, or **60** minutes) with a circular progress ring, log completed minutes automatically, and view subject-by-subject study time breakdowns.
- **Customization & Themes:** Toggle **Light Mode** and **Dark Mode**, set weekly study hour goals, choose default timer durations, and toggle delete confirmation prompts.

## 3. Technologies Used
- **Framework & Language:** Flutter (Material 3), Dart
- **Local Storage:** SQLite (`sqflite`, `path`) and `shared_preferences`
- **State Management:** `ChangeNotifier` & `ListenableBuilder`
- **Testing:** `flutter_test` (Automated unit tests for task operations, study logging, countdowns, and validation)

## 4. Application Screenshots
| Dashboard | Add Task | Tasks & Schedule | Focus Timer |
| :---: | :---: | :---: | :---: |
| ![Dashboard](screenshots/dashboard.png) | ![Add Task](screenshots/add_task.png) | ![Tasks & Schedule](screenshots/tasks.png) | ![Focus Timer](screenshots/focus_timer.png) |

## 5. How to Run Locally
1. Install the Flutter SDK and Android SDK.
2. Clone the repository:
bash
git clone https://github.com/Dannytech04/student-study-planner.git
cd student-study-planner
3. Install dependencies and run on a connected Android device:
bash
flutter pub get
flutter run

## 6. Automated Testing
Run unit tests for task filtering, CRUD operations, study session logging, exam countdowns, and validation:
bash
flutter test

## 7. Known Limitations & Future Improvements
- **Limitations:** Stores tasks, study logs, and preferences locally on a single device without cloud backup or multi-device sync.
- **Future Improvements:** Add subject-specific exam filters, study streak tracking, and custom course management.

**[Download Android APK (v1.0.0)](https://github.com/Dannytech04/student-study-planner/releases/latest)**
