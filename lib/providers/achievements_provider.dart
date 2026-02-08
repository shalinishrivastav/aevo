import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/achievement.dart';
import '../providers/tasks_provider.dart';
import '../providers/meetings_provider.dart';
import '../services/achievement_remote.dart';

class AchievementsProvider with ChangeNotifier {
  final FirebaseAuth _auth;
  final TasksProvider _tasksProvider;
  final MeetingsProvider _meetingsProvider;
  final AchievementRemoteService _remote;

  List<Achievement> _achievements = const [];
  List<Achievement> get achievements => _achievements;

  AchievementsProvider({
    FirebaseAuth? auth,
    required TasksProvider tasksProvider,
    required MeetingsProvider meetingsProvider,
    AchievementRemoteService? remote,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _tasksProvider = tasksProvider,
       _meetingsProvider = meetingsProvider,
       _remote = remote ?? AchievementRemoteService() {
    _recompute();
    _tasksProvider.addListener(_recompute);
    _meetingsProvider.addListener(_recompute);
  }

  void _recompute() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final completedTasks = _tasksProvider.completedCount;
    final totalTasks = _tasksProvider.totalCount;
    final hasMeetingToday = _meetingsProvider.meetings.any((m) {
      final now = DateTime.now();
      return m.startAt.year == now.year &&
          m.startAt.month == now.month &&
          m.startAt.day == now.day;
    });

    final base = <Achievement>[
      Achievement(
        id: 'first_task',
        title: 'First Step',
        description: 'Complete your first task',
        earned: completedTasks >= 1,
      ),
      Achievement(
        id: 'five_tasks',
        title: 'High Five',
        description: 'Complete 5 tasks',
        earned: completedTasks >= 5,
      ),
      Achievement(
        id: 'task_master',
        title: 'Task Master',
        description: 'Reach 20 completed tasks',
        earned: completedTasks >= 20,
      ),
      Achievement(
        id: 'meeting_day',
        title: 'Meeting Day',
        description: 'Have a meeting scheduled today',
        earned: hasMeetingToday,
      ),
      Achievement(
        id: 'half_complete',
        title: 'Halfway There',
        description: 'Complete 50% of your current tasks',
        earned: totalTasks == 0 ? false : (completedTasks / totalTasks) >= 0.5,
      ),
    ];

    // Load previous earned states from remote and merge
    final earnedRemote = await _remote.fetchAll(user.uid);
    final merged = base.map((a) {
      final prev = earnedRemote[a.id];
      final shouldEarn = a.earned || (prev ?? false);
      return a.copyWith(earned: shouldEarn);
    }).toList();

    // Persist newly earned
    for (final a in merged) {
      final wasEarned = earnedRemote[a.id] ?? false;
      if (a.earned && !wasEarned) {
        await _remote.setEarned(user.uid, a.id, true);
      }
    }

    _achievements = merged;
    notifyListeners();
  }
}
