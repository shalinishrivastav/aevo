import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
import '../services/task_remote.dart';
import 'package:uuid/uuid.dart';
import '../services/notification_service.dart';

class TasksProvider with ChangeNotifier {
  final TaskRemoteService _remote;
  final FirebaseAuth _auth;

  List<Task> _tasks = [];
  bool _loading = false;
  StreamSubscription<List<Task>>? _tasksSub;
  StreamSubscription<User?>? _authSub;

  List<Task> get tasks => _tasks;
  bool get isLoading => _loading;
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.completed).length;
  double get completionRatio =>
      totalCount == 0 ? 0 : completedCount / totalCount;

  TasksProvider({TaskRemoteService? remote, FirebaseAuth? auth})
    : _remote = remote ?? TaskRemoteService(),
      _auth = auth ?? FirebaseAuth.instance {
    _authSub = _auth.authStateChanges().listen((user) {
      _handleUserChanged(user);
    });
    _handleUserChanged(_auth.currentUser);
  }

  Future<void> _handleUserChanged(User? user) async {
    await _tasksSub?.cancel();
    _tasksSub = null;

    if (user == null) {
      //Clear all data — since user logged out.
      _tasks = [];
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      _tasks = await _remote.fetchAll(user.uid);

      // Add sample tasks if this is a new user with no tasks
      if (_tasks.isEmpty) {
        await _addSampleTasks(user.uid);
        _tasks = await _remote.fetchAll(user.uid);
      }
    } catch (_) {
      // Ignore; loadTasks already falls back locally
    }
    _loading = false;
    notifyListeners();

    // Add retry logic for connection issues
    _tasksSub = _remote
        .watchAll(user.uid)
        .listen(
          (tasks) {
            _tasks = tasks;
            notifyListeners();
          },
          onError: (error) {
            debugPrint('Tasks stream error: $error');
            // Try to reconnect after a delay
            Future.delayed(const Duration(seconds: 5), () {
              if (_auth.currentUser != null) {
                _handleUserChanged(_auth.currentUser);
              }
            });
          },
        );
  }

  int _notifIdFor(Task task) =>
      task.id.hashCode & 0x7fffffff; //geenraet unique sid

  Future<void> _addSampleTasks(String userId) async {
    final sampleTasks = [
      {
        'title': 'Complete daily reading',
        'description': 'Read for 30 minutes to improve focus and learning',
        'priority': 2,
        'dueAt': DateTime.now().add(const Duration(days: 1)),
      },
      {
        'title': 'Practice mindfulness',
        'description': 'Take 10 minutes for breathing exercises or meditation',
        'priority': 1,
        'dueAt': DateTime.now().add(const Duration(hours: 2)),
      },
      {
        'title': 'Organize study materials',
        'description': 'Sort and organize your books, notes, and supplies',
        'priority': 3,
        'dueAt': DateTime.now().add(const Duration(days: 3)),
      },
      {
        'title': 'Connect with mentor',
        'description': 'Schedule a check-in meeting with your mentor',
        'priority': 1,
        'dueAt': DateTime.now().add(const Duration(days: 2)),
      },
    ];

    final _uuid = const Uuid(); //prepare the genenerator
    for (final taskData in sampleTasks) {
      final task = Task(
        id: _uuid.v4(), //generates unique id
        title: taskData['title'] as String,
        description: taskData['description'] as String,
        priority: taskData['priority'] as int,
        dueAt: taskData['dueAt'] as DateTime,
        updatedAt: DateTime.now(),
      );
      await _remote.upsertTask(userId, task); //saves to Firebase
    }
  }

  Future<void> addTask({
    required String title,
    String? description,
    int priority = 2,
    DateTime? dueAt,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final _uuid = const Uuid();
    final created = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      priority: priority,
      dueAt: dueAt,
      updatedAt: DateTime.now(),
    );
    await _remote.upsertTask(user.uid, created);
    if (dueAt != null) {
      await NotificationService().scheduleNotification(
        id: _notifIdFor(created),
        title: 'Task due: $title',
        body: description ?? 'Remember to complete your task',
        scheduleAt: dueAt,
      );
    }
  }

  Future<void> toggleComplete(Task task) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final updated = task.copyWith(
      completed: !task.completed,
      updatedAt: DateTime.now(),
    );
    await _remote.upsertTask(user.uid, updated);
    if (updated.completed) {
      await NotificationService().cancel(_notifIdFor(updated));
    }
  }

  Future<void> editTask(
    Task task, {
    String? title,
    String? description,
    int? priority,
    DateTime? dueAt,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final updated = task.copyWith(
      title: title,
      description: description,
      priority: priority,
      dueAt: dueAt,
      updatedAt: DateTime.now(),
    );
    await _remote.upsertTask(user.uid, updated);
    await NotificationService().cancel(_notifIdFor(updated));
    if (updated.dueAt != null && !updated.completed) {
      await NotificationService().scheduleNotification(
        id: _notifIdFor(updated),
        title: 'Task due: ${updated.title}',
        body: updated.description ?? 'Remember to complete your task',
        scheduleAt: updated.dueAt!,
      );
    }
  }

  Future<void> deleteTask(Task task) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _remote.deleteTask(user.uid, task.id);
    await NotificationService().cancel(_notifIdFor(task));
  }

  @override
  void dispose() {
    _tasksSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
