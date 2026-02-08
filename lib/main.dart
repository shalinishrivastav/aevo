import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:aevo_app/providers/auth_provider.dart';
import 'package:aevo_app/providers/tasks_provider.dart';
import 'package:aevo_app/providers/meetings_provider.dart';
import 'package:aevo_app/providers/todos_provider.dart';
import 'package:aevo_app/providers/achievements_provider.dart';
import 'package:aevo_app/providers/chat_provider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main/dashboard_screen.dart';
import 'screens/main/tasks_screen.dart';
import 'screens/main/chat_screen.dart';
import 'screens/main/profile_screen.dart';
import 'screens/main/calendar_screen.dart';
import 'services/notification_service.dart';
import 'services/connection_service.dart';

import 'firebase_options.dart';

/// Main entry point of the Aevo App
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable Realtime Database
  FirebaseDatabase.instance.setPersistenceEnabled(true);

  // Set connection timeout and retry settings
  FirebaseDatabase.instance
      .setLoggingEnabled(false); // Disable debug logs in production

  // Initialize local notifications
  await NotificationService().init();

  // Start connection monitoring
  ConnectionService().startMonitoring();

  runApp(const AevoApp());
}

/// Root widget of the application
class AevoApp extends StatelessWidget {
  const AevoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TasksProvider()),
        ChangeNotifierProvider(create: (_) => MeetingsProvider()),
        ChangeNotifierProvider(create: (_) => TodosProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ConnectionService()),
        ChangeNotifierProxyProvider2<TasksProvider, MeetingsProvider,
            AchievementsProvider>(
          create: (context) => AchievementsProvider(
            tasksProvider: context.read<TasksProvider>(),
            meetingsProvider: context.read<MeetingsProvider>(),
          ),
          update: (context, tasks, meetings, prev) =>
              prev ??
              AchievementsProvider(
                tasksProvider: tasks,
                meetingsProvider: meetings,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Aevo - Mentorship Platform',
        debugShowCheckedModeBanner: false,

        // App theme
        theme: ThemeData(
          colorScheme: const ColorScheme(
            brightness: Brightness.light,
            primary: Color(0xFF99B2F5),
            onPrimary: Colors.white,
            secondary: Color(0xFFF5793B),
            onSecondary: Colors.white,
            tertiary: Color(0xFFF3ADCC),
            onTertiary: Colors.black,
            error: Color(0xFFB00020),
            onError: Colors.white,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          useMaterial3: true,

          // Card theme
          cardTheme: const CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
          ),

          // Input decoration theme
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),

        home:
            const AuthWrapper(), //shows login screen if not authenticated, dashboard if authenticated
      ),
    );
  }
}

/// Wrapper to handle authentication state
/// Shows login screen if not authenticated, dashboard if authenticated
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        debugPrint(
            'AuthWrapper: currentUser = ${authProvider.currentUser?.uid ?? 'null'}');
        // Check if user is logged in
        if (authProvider.currentUser != null) {
          return const MainScreen();
        } else {
          return const SignupScreen();
        }
      },
    );
  }
}

/// Main screen with bottom navigation bar
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // List of screens for bottom navigation
  final List<Widget> _screens = [
    const DashboardScreen(),
    const CalendarScreen(),
    const TasksScreen(),
    const ChatScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
