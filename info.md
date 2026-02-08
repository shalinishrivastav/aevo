# Aevo Flutter App – Complete Codebase Guide (For Beginners)

This document explains every important folder and file in the project, how they work together, and a step‑by‑step of how the app was built. It also covers what common Flutter commands do and how the Firebase pieces fit in.

## 1) What’s in a Flutter Project?

A typical Flutter app has these top-level items:
- `lib/`: All your Dart code. This is where almost everything lives.
- `android/` and `ios/`: Native platform projects used for building/running on Android and iOS. You rarely edit most files here, except Gradle config or adding `google-services.json` / `GoogleService-Info.plist`.
- `test/`: Unit and widget tests.
- `pubspec.yaml`: Dependencies and app metadata.
- `README.md`: Project documentation.

This project adds:
- `info.md`: This guide.

## 2) Commands You’ll Use

- `flutter pub get`
  - Looks at `pubspec.yaml` and downloads dependencies (packages) into your local cache. It also writes a `pubspec.lock` to pin exact versions.
- `flutter run`
  - Builds and deploys your app to a selected device/emulator, then attaches the debugger. Shows logs in the terminal and supports hot reload (`r`).
- `flutter clean`
  - Deletes build artifacts when things get weird; then run `flutter pub get` again.
- `flutter analyze`
  - Static analysis for Dart code; shows lints and potential issues.
- `flutter test`
  - Runs tests under `test/`.

## 3) High-Level Architecture (MVVM + Provider)

- Models: Plain data classes that represent things (Task, Todo, Meeting, Achievement, ChatMessage).
- Services: Do work (DB access, Firebase, notifications, connectivity, chat logic).
- Providers: Glue layer (ChangeNotifiers) that expose state to widgets and orchestrate services.
- Screens/Widgets: UI that reads data from providers and renders it.

This separation keeps code clean and testable.

## 4) lib/ Directory – File-by-File

### 4.1 Entry and App Shell

- `lib/main.dart`
  - Initializes Firebase (`Firebase.initializeApp()`), enables Realtime Database persistence once, starts `ConnectionService`, and wires up `MultiProvider` (Auth, Tasks, Todos, Meetings, Achievements, Chat, Connection).
  - Defines theme: color palette + `GoogleFonts.poppins()`.
  - Sets the home widget to an `AuthWrapper` which decides whether to show `SignupScreen` or the main app after login.
  - Registers routes or bottom navigation destinations (Dashboard, Tasks, Calendar, Chat, Profile, Analytics).

- `lib/screens/auth/login_screen.dart`
  - UI for email/password login.
  - Calls `AuthProvider` to sign in, shows errors via `try/catch`, and navigates to Main screen.

- `lib/screens/auth/signup_screen.dart`
  - UI for new user registration (student‑only).
  - Creates the user with `AuthProvider`, writes initial profile data, then navigates to Main screen.

### 4.2 Models (Data Structures)

- `lib/models/task.dart`
  - Fields: `id`, `title`, `description`, `completed`, `priority`, `createdAt`, `dueAt`, `updatedAt`.
  - Provides map/JSON serialization for SQLite and Firebase.

- `lib/models/todo_item.dart`
  - Fields: `id`, `title`, `completed`, timestamps.

- `lib/models/meeting.dart`
  - Fields: `id`, `title`, `description`, `startAt`, `endAt`, `location`, timestamps.

- `lib/models/achievement.dart`
  - Fields: `id`, `title`, `description`, `earned`, `icon`, `criteria`.

- `lib/models/chat_message.dart`
  - Fields: `id`, `text`, `isUser`, `createdAt`.

### 4.3 Services (Doing the Work)

- `lib/services/connection_service.dart`
  - Listens to Firebase path `.info/connected` and exposes a boolean `isConnected` to UI via `ChangeNotifier`.

- `lib/services/notification_service.dart`
  - Initializes `flutter_local_notifications` and requests notification + exact alarm permissions on Android.
  - Schedules one‑shot and simple repeating notifications.
  - Helper methods to schedule reminders for tasks, todos, and meetings.

  - Firebase‑only: this project now uses Realtime Database only (SQLite removed).

- `lib/services/task_remote.dart`, `meeting_remote.dart`, `todo_remote.dart`
  - Firebase Realtime Database CRUD under `/users/{uid}/...` paths (tasks/todos/meetings).
  - Persistence is enabled once in `main.dart`.

- `lib/services/achievement_remote.dart`
  - Reads/writes achievements under `/achievements/{uid}/...`.

- `lib/services/user_profile_service.dart`
  - Loads and updates user profile: `name`, `email` (stored in DB), `bio`, `phone`, `avatar`.
  - Updates `displayName` in Firebase Auth; email change is stored in DB to avoid re‑auth complexity.

- `lib/services/chat_service.dart`
  - Lightweight rule‑based responses for the AI helper.
  - Can generate a progress summary by reading provider state (tasks/todos/meetings).

- `lib/services/meetings_repository.dart`, `lib/services/todos_repository.dart` (if present)
  - Orchestrate between local and remote for consistent fetch/update flows.

### 4.4 Providers (State Layer)

- `lib/providers/auth_provider.dart`
  - Wraps `FirebaseAuth`. Exposes `currentUser`, `displayName`, `userEmail`, `profileImageUrl`.
  - Notifies listeners on auth changes.

- `lib/providers/tasks_provider.dart`
  - Listens for auth changes; when a user logs in, subscribes to Firebase tasks stream and exposes it to UI.
  - Adds initial sample tasks for brand‑new users.
  - Schedules or cancels notifications on add/update/delete.
  - Retries stream subscription on transient errors.

- `lib/providers/todos_provider.dart`
  - Similar to tasks provider but for quick todos (Firebase‑only).

- `lib/providers/meetings_provider.dart`
  - Manages meeting list and watches Firebase changes; includes retry logic.

- `lib/providers/achievements_provider.dart`
  - Computes which achievements are earned based on tasks/todos/meetings state.

- `lib/providers/chat_provider.dart`
  - Stores message list and calls `ChatService` for replies.

### 4.5 Screens (UI)

- `lib/screens/main/dashboard_screen.dart`
  - Shows greeting, connection status, quick stats, mini 7‑day trend chart (`fl_chart`), achievements preview, and a courses section with external links (`url_launcher`).
  - Requests notification permissions if needed.
  - Uses `flutter_animate` to fade/slide sections in.

- `lib/screens/main/tasks_screen.dart`
  - Two tabs: Tasks and To‑Dos; a single FloatingActionButton adds a task or todo depending on the active tab.
  - When you complete a task, a happy‑face overlay animates to celebrate.

- `lib/screens/main/calendar_screen.dart`
  - Uses `table_calendar` to show a compact calendar of meetings.
  - Overview chips (Today/Upcoming/This Week) in a `Wrap` to avoid overflow. Calendar height constrained to prevent pixel overflow.

- `lib/screens/main/profile_screen.dart`
  - Shows profile details (name, email, bio, phone, avatar). Uses `Consumer<AuthProvider>` for real‑time updates.
  - Sign‑out clears nav stack and returns to `SignupScreen`.

- `lib/screens/main/edit_profile_screen.dart`
  - Full‑screen editor for name, bio, email, phone, and avatar selection from presets.

- `lib/screens/main/chat_screen.dart`
  - Simple chat UI that sends messages to `ChatProvider` and shows AI responses.

- `lib/screens/main/analytics_screen.dart`
  - Larger analytics view than dashboard: 14‑day completion trend, streak cards, and counters using `fl_chart`.

### 4.6 Other Files

- `pubspec.yaml`
  - Lists dependencies like `firebase_core`, `firebase_auth`, `firebase_database`, `provider`, `sqflite`, `table_calendar`, `fl_chart`, `flutter_animate`, `google_fonts`, `url_launcher`, `timezone`.
  - Assets and fonts would also be declared here (fonts via `google_fonts` at runtime, so no asset font file needed).

- `test/widget_test.dart`
  - Minimal widget test that ensures the app builds and shows the welcome/login text.

## 5) Android Notes (Why your build.gradle changed)

- Some packages need Java 8+ APIs (e.g., `flutter_local_notifications`). Android solves this via “core library desugaring”. We enabled it in the Android Gradle configuration and added `desugar_jdk_libs` dependency so builds succeed.

## 6) Firebase Setup – What You Need Online

- Create a Firebase project.
- Enable Authentication → Email/Password.
- Enable Realtime Database. For development, start in test mode; later add secure rules.
- Download config files and place them:
  - Android: `android/app/google-services.json`
  - iOS: `ios/Runner/GoogleService-Info.plist`
- The app enables Realtime Database offline persistence once in `main.dart`. Don’t call it elsewhere.

## 7) End-to-End Flow (How the App Works at Runtime)

1) App starts → `main.dart` initializes Firebase and providers, sets theme.
2) `AuthWrapper` checks `FirebaseAuth.currentUser`:
   - If null → show `SignupScreen`.
   - If logged in → show main navigation (Dashboard, Tasks, Calendar, Chat, Profile, Analytics).
3) Providers subscribe to the current user’s data (tasks/todos/meetings) and keep local SQLite cache in sync.
4) UI screens listen to providers and render lists, charts, and stats.
5) Actions like add/edit/complete trigger provider methods → update SQLite and Firebase → schedule/cancel notifications.
6) Chat reads provider state to answer “summary/progress” questions.

## 8) Step-by-Step: How This App Was Built

1) Project Initialization
   - Created Flutter app; added `provider` for state management.
   - Integrated Firebase core/auth/database; added config files to platforms.
   - Enabled Realtime Database persistence and set up `ConnectionService`.

2) Data Models
   - Defined `Task`, `TodoItem`, `Meeting`, `Achievement`, `ChatMessage` with serialization helpers.

3) Local + Remote Services
   - Implemented SQLite services for tasks/todos/meetings for offline‑first UX.
   - Implemented Firebase services for the same and achievements.
   - Centralized persistence enabling in `main.dart` to avoid duplicate listeners.

4) Providers
   - Built providers to glue SQLite and Firebase, expose lists, and handle retries on stream errors.
   - Added initial sample tasks for fresh accounts.

5) Screens
   - Dashboard with quick stats and a mini trend chart (`fl_chart`).
   - Tasks/To‑Dos with a single FAB and a happy‑face completion overlay.
   - Calendar with `table_calendar` in a compact layout.
   - Profile and Edit Profile with live updates.
   - Chat that uses providers to answer progress questions.
   - Analytics screen for richer charts and streaks.

6) Notifications
   - Implemented `NotificationService` with permission prompts.
   - Added schedule/cancel hooks in task/meeting/todo flows.

7) Polish & Theming
   - Applied unified palette (Pastel Blue/Orange/Pink/Yellow) and `Poppins` font.
   - Added subtle animations via `flutter_animate` on dashboard/achievements and the task completion celebration.

8) Debugging & Fixes
   - Fixed `DefaultTabController` context issue in Tasks.
   - Upgraded Firebase packages to resolve `PigeonUserDetails` error.
   - Ensured sign‑out clears nav stack.
   - Constrained calendar height to eliminate overflow.

## 9) How to Work With It

- Installing dependencies: run `flutter pub get` once after cloning or editing `pubspec.yaml`.
- Running the app:
  - Ensure an emulator is running (Android Studio Device Manager or `flutter emulators --launch <id>`).
  - Run `flutter run` and pick the emulator/device.
- Editing code:
  - UI changes are usually in `lib/screens/...`.
  - Business logic/state in `lib/providers/...`.
  - DB and Firebase logic in `lib/services/...`.
  - Models in `lib/models/...`.

## 10) Tips for Beginners

- Hot Reload: Press `r` in the run console for most UI changes to reload instantly.
- Debugging: Add `debugPrint('message')` in Dart to see logs.
- Don’t duplicate Firebase persistence or `keepSynced(true)` in multiple places; it can crash listeners.
- When stuck, try `flutter clean`, `flutter pub get`, then run again.

---
If you want deeper file‑by‑file walkthroughs with code snippets, ask for any specific file (e.g., `lib/providers/tasks_provider.dart`) and I’ll annotate it inline.
