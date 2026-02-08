# Aevo App (Student)

A Flutter learning and self‑mentoring app designed for autistic students. The student-only experience includes onboarding, goals/progress, tasks and to‑dos, a meetings calendar, reminders, achievements, and an AI helper that can summarize progress.

## Highlights

- 🔐 Firebase Auth (email/password). App starts on Signup.
- 🏠 Dashboard with streaks, progress, achievements preview, mini trend chart, and courses section (external links).
- ✅ Tasks (Firebase Realtime Database) with completion and notifications.
- 📝 To‑Dos (Firebase Realtime Database).
- 📅 Meetings Calendar (Firebase Realtime Database) with CRUD and reminders.
- 🔔 Local notifications for tasks/meetings using `flutter_local_notifications` + `timezone`.
- 🤖 AI Chat helper: summaries like “What’s my progress report?” and reminders/scheduling intent.
- 👤 Edit Profile screen (no dialog): name, bio, email, phone, avatar presets. Live UI updates.
- 🌐 Connection monitor with `.info/connected`.
- 📊 Analytics: Full Analytics screen with 14‑day completion trend and streak cards (`fl_chart`).
- 🎞️ Animations: Fade/slide-in sections on Dashboard, earned‑badge scale animation, celebratory happy‑face overlay when a task is completed (`flutter_animate`).
- 🎨 Polished pastel UI with Google Fonts (Poppins) and unified color palette.

Student-only: All mentor UI/logic removed.

## Tech Stack

- Flutter 3.x
- State management: `provider`
- Storage: Firebase Realtime Database (Firebase-only; no local SQLite)
- Cloud: Firebase Auth + Realtime Database
- Notifications: `flutter_local_notifications`, `timezone`
- UI: `google_fonts`, `table_calendar`, `flutter_svg`, `fl_chart`, `flutter_animate`, `lottie` (optional)
- Other: `uuid`, `intl`, `shared_preferences`, `url_launcher`

## Firebase Data Model (Realtime Database)

```
/users/{uid} {
  name, email, bio, phone, avatar, createdAt, updatedAt
}
/tasks/{uid}/{taskId} {
  id, title, description, completed, priority, createdAt, dueAt, updatedAt
}
/todos/{uid}/{todoId} {
  id, title, completed, createdAt, updatedAt
}
/meetings/{uid}/{meetingId} {
  id, title, description, startAt, endAt, location, createdAt, updatedAt
}
/achievements/{uid}/{achievementId} {
  id, title, description, earned, icon, criteria
}
```

Realtime Database persistence is enabled globally once in `main.dart`.

## Project Structure (key files only)

```
lib/
  main.dart                         # Firebase init, theme, providers, routing
  models/
    task.dart                       # Task model + SQLite/Firebase serialization
    todo_item.dart                  # To‑Do model + serialization
    meeting.dart                    # Meeting model + serialization
    achievement.dart                # Achievement model
    chat_message.dart               # Chat message model
  providers/
    auth_provider.dart              # Firebase auth state + profile image/url
    tasks_provider.dart             # Tasks + notifications + retry on stream errors
    meetings_provider.dart          # Meetings + notifications + retry
    todos_provider.dart             # To‑Dos + retry
    achievements_provider.dart      # Computes earned badges
    chat_provider.dart              # Bridges UI to ChatService
  services/
    connection_service.dart         # `.info/connected` monitor
    notification_service.dart       # Local notifications + permission requests
    task_remote.dart / meeting_remote.dart / todo_remote.dart # Realtime DB CRUD
    achievement_remote.dart         # Achievements storage
    user_profile_service.dart       # Profile fetch/update (name, bio, phone, avatar, email in DB)
    chat_service.dart               # AI summaries using providers
  screens/
    auth/
      login_screen.dart             # Login; pushes to Main on success
      signup_screen.dart            # Signup; student-only; pushes to Main
    main/
      dashboard_screen.dart         # Stats, streak, mini trend chart, quick links, courses, notifications prompt
      analytics_screen.dart         # 14‑day trend + streak cards (fl_chart)
      tasks_screen.dart             # Tabs: Tasks | To‑Dos, one FAB to add
      calendar_screen.dart          # TableCalendar; chips wrap; compact rows
      chat_screen.dart              # AI chat UI; passes providers to ChatService
      profile_screen.dart           # Profile; navigates to full-screen editor
      edit_profile_screen.dart      # Full-screen editor (no dialog)
```

## What Each Major Component Does

- `AuthProvider`: Handles auth state; exposes `displayName`, `userEmail`, `profileImageUrl`; robust logs and safe updates.
- `TasksProvider`/`TodosProvider`/`MeetingsProvider`: Manage lists from Firebase and schedule notifications. Include retry logic for transient stream errors.
- `ChatService`: Creates AI replies. Generates progress reports summarizing tasks, todos, and upcoming meetings using provider state.
- `UserProfileService`: Reads/writes profile fields in Realtime DB. Email is updated in DB only (Firebase Auth email change requires re-auth flow; excluded by design).
- `NotificationService`: Initializes plugin, requests Android notification + exact alarm permissions, schedules one‑shot and simple repeating reminders; convenience helpers for tasks/meetings/todos.
- `ConnectionService`: Notifies UI of Realtime Database connectivity using `.info/connected`.
- `CalendarScreen`: Uses `table_calendar`. Overflow avoided by `Wrap` chips and compact heights; calendar placed in a fixed‑height container to prevent pixel overflow.
- `TasksScreen`: `DefaultTabController` + single FAB that adds task or to‑do depending on active tab.
- `TasksScreen` UX: When an incomplete task is checked, a happy face appears and animates briefly as positive feedback.
- `ProfileScreen` → `EditProfileScreen`: Full-screen editor for name, bio, email, phone, avatar presets; saves and reloads user; shows snackbar.
- `ProfileScreen` Sign‑Out: Logs out and hard-navigates back to Signup, clearing navigation stack.

## Setup

1. Install tools
   ```bash
   flutter --version
   ```

2. Fetch packages
   ```bash
   flutter pub get
   ```

3. Configure Firebase
   - Create a Firebase project (`console.firebase.google.com`).
   - Enable Authentication → Email/Password.
   - Enable Realtime Database → Start in test mode (for development) and then secure rules for prod.
   - Download platform configs and place:
     - Android: `android/app/google-services.json`
     - iOS: `ios/Runner/GoogleService-Info.plist`

4. Android Gradle (already configured in project)
   - Core library desugaring enabled to satisfy `flutter_local_notifications` requirements.

5. Run on emulator/device
   ```bash
   flutter emulators
   flutter emulators --launch Pixel_6   # or your AVD id
   flutter run -d emulator-5554         # or select from device list
   ```

## Commands You’ll Use Often

```bash
flutter clean && flutter pub get
flutter run
flutter analyze
flutter test
```

## Troubleshooting

- App stuck after login/signup: fixed by explicit navigation to Main screen; ensure network is available.
- Realtime DB crash about `setPersistenceEnabled`: fixed by calling it once in `main.dart` only. Do not re-enable elsewhere.
- Type errors with old Firebase SDKs: use the versions pinned in `pubspec.yaml` (project updated to support `firebase_auth` v6).
- Calendar overflow: handled via compact row heights and chips wrapped in `Wrap`.
- Notifications not shown: grant notification and exact alarm permissions; ensure device time zone initialized.
 - No animations visible: ensure the first Dashboard build is visible; sections fade/slide on initial load. Task completion shows a center happy‑face overlay.

## Design

Pastel palette with Poppins font.
- Primary (Pastel Blue): #99B2F5
- Secondary (Warm Orange): #F5793B
- Tertiary (Soft Pink): #F3ADCC
- Accent (Golden Yellow): #FDCB5A
- Text on light: Black (#000000)
- Background: White (#FFFFFF)

Typography: `GoogleFonts.poppins()` is applied app‑wide.

Micro‑interactions:
- Dashboard sections fade + slide in.
- Mini trend chart animates on appearance.
- Achievements earned badge scales in; locked shows a compact lock chip.
- Task completion shows a celebratory happy‑face overlay.

## Analytics & Reports
- Dashboard mini 7‑day completion trend.
- Dedicated `AnalyticsScreen` with 14‑day trend, active streak, upcoming counts.
- Chat “summary” keyword generates a progress report using providers (tasks, todos, meetings).

## Evaluation Rubric (Weights)
- Design & UI/UX: 15%
- Functionality: 20%
- Innovation & Creativity: 10%
- Technical Complexity: 15%
- Security & Data Management: 10%
- Testing & Debugging: 10%
- Team Collaboration: 5%
- Documentation: 5%
- Presentation & Demo & Viva: 10%

## License

MIT License
