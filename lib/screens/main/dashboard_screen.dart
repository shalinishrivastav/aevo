import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aevo_app/providers/auth_provider.dart';
import 'package:aevo_app/providers/tasks_provider.dart';
import 'package:aevo_app/providers/todos_provider.dart';
import 'package:aevo_app/services/connection_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import removed: analytics screen button not shown on dashboard
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:aevo_app/services/notification_service.dart';

/// Dashboard screen showing user's goals, progress, and streaks
/// Main landing page after login
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Connection status indicator
              _buildConnectionStatus(context),
              const SizedBox(height: 12),
              _buildNotificationsPrompt(context),
              const SizedBox(height: 16),
              // Header with greeting
              _buildHeader(context),
              const SizedBox(height: 32),

              // Progress card
              _buildProgressCard(context)
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 24),

              // Mini trend chart
              _buildMiniTrend(context)
                  .animate()
                  .fadeIn(duration: 700.ms, delay: 60.ms)
                  .slideY(begin: 0.14, end: 0),
              const SizedBox(height: 24),

              // Streaks section
              _buildStreakSection(context)
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 100.ms)
                  .slideY(begin: 0.12, end: 0),
              const SizedBox(height: 24),

              // Quick stats
              _buildQuickStats(context)
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 150.ms)
                  .slideY(begin: 0.12, end: 0),
              const SizedBox(height: 24),

              // Goals section
              _buildGoalsSection(context)
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: 0.12, end: 0),
              const SizedBox(height: 24),

              // Courses section
              _buildCoursesSection(context)
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 250.ms)
                  .slideY(begin: 0.12, end: 0),
              const SizedBox(height: 24),

              // Analytics entry removed as requested
            ],
          ),
        ),
      ),
    );
  }

  /// Builds header with greeting and user info
  Widget _buildHeader(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userName = authProvider.displayName ?? 'Student';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $userName!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Let\'s continue your learning journey',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.6),
                    ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.notifications_none,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  /// Builds courses section with external links
  Widget _buildCoursesSection(BuildContext context) {
    final courses = [
      (
        'Understanding Autism Basics',
        'Short articles and videos to get started',
        Uri.parse('https://www.autismspeaks.org/what-autism')
      ),
      (
        'Social Skills Practice',
        'Structured activities to build communication',
        Uri.parse(
            'https://www.autism.org.uk/advice-and-guidance/topics/communication')
      ),
      (
        'Daily Routines and Independence',
        'Tips and tools for daily living skills',
        Uri.parse(
            'https://childmind.org/article/helping-kids-with-autism-build-daily-living-skills/')
      ),
    ];

    Future<void> open(Uri url) async {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Courses',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        for (final c in courses)
          Card(
            child: ListTile(
              leading: Icon(Icons.menu_book,
                  color: Theme.of(context).colorScheme.primary),
              title: Text(c.$1, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle:
                  Text(c.$2, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => open(c.$3),
            ),
          ),
      ],
    );
  }

  /// Builds progress card showing overall progress based on tasks completion
  Widget _buildProgressCard(BuildContext context) {
    return Consumer<TasksProvider>(
      builder: (context, tasksProvider, _) {
        final ratio = tasksProvider.completionRatio;
        final percent = (ratio * 100).toInt();
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primary.withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Overall Progress',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: ratio,
                backgroundColor: Colors.white30,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                minHeight: 12,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$percent% Complete',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    ':)',
                    style: TextStyle(fontSize: 28),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds streak section
  Widget _buildStreakSection(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStreakCard(
            context,
            icon: Icons.local_fire_department,
            title: '5 Day Streak',
            subtitle: 'Keep it up!',
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStreakCard(
            context,
            icon: Icons.star,
            title: '42 Points',
            subtitle: 'Great job!',
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  /// Mini completion trend (last 7 days)
  Widget _buildMiniTrend(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    final fmt = DateFormat('MMMd');
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 6));
    final days = List.generate(
        7, (i) => DateTime(start.year, start.month, start.day + i));
    final map = {for (final d in days) fmt.format(d): 0};
    for (final t in tasksProvider.tasks) {
      if (t.completed) {
        final when = t.updatedAt ?? t.createdAt;
        if (when.isAfter(start.subtract(const Duration(days: 1)))) {
          final k = fmt.format(DateTime(when.year, when.month, when.day));
          if (map.containsKey(k)) map[k] = (map[k] ?? 0) + 1;
        }
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= days.length)
                          return const SizedBox.shrink();
                        return Text(DateFormat('E').format(days[idx]),
                            style: const TextStyle(fontSize: 10));
                      },
                    )),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (days.length - 1).toDouble(),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      spots: [
                        for (int i = 0; i < days.length; i++)
                          FlSpot(i.toDouble(),
                              (map[fmt.format(days[i])] ?? 0).toDouble())
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds individual streak card
  Widget _buildStreakCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds quick stats section
  Widget _buildQuickStats(BuildContext context) {
    return Consumer2<TasksProvider, TodosProvider>(
      builder: (context, tasksProvider, todosProvider, _) {
        final completedTodos =
            todosProvider.items.where((todo) => todo.completed).length;
        final totalTodos = todosProvider.items.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Stats',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Tasks Completed',
                    tasksProvider.completedCount.toString(),
                    Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Total Tasks',
                    tasksProvider.totalCount.toString(),
                    Icons.list_alt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'To-Dos Completed',
                    completedTodos.toString(),
                    Icons.check_box,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Total To-Dos',
                    totalTodos.toString(),
                    Icons.assignment,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Builds individual stat item
  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds goals section
  Widget _buildGoalsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Goals',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        _buildGoalCard(
          context,
          title: 'Complete Daily Tasks',
          progress: context.watch<TasksProvider>().completionRatio,
          deadline: 'Due: Today',
        ),
        const SizedBox(height: 12),
        _buildGoalCard(
          context,
          title: 'Practice Communication',
          progress: 0.4,
          deadline: 'Due: This Week',
        ),
      ],
    );
  }

  /// Builds individual goal card
  Widget _buildGoalCard(
    BuildContext context, {
    required String title,
    required double progress,
    required String deadline,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Chip(
                  label: Text(deadline),
                  padding: EdgeInsets.zero,
                  labelStyle: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toInt()}% complete',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds connection status indicator
  Widget _buildConnectionStatus(BuildContext context) {
    final connectionService = ConnectionService();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: connectionService.isConnected
            ? Colors.green.withOpacity(0.1)
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: connectionService.isConnected ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connectionService.isConnected ? Icons.wifi : Icons.wifi_off,
            size: 16,
            color: connectionService.isConnected ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 8),
          Text(
            connectionService.isConnected ? 'Connected' : 'Offline Mode',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: connectionService.isConnected
                      ? Colors.green
                      : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  /// Notifications permission prompt
  Widget _buildNotificationsPrompt(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.notifications_active_outlined, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Enable notifications for reminders',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        TextButton(
          onPressed: () async {
            await NotificationService().init();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Notification permissions requested')),
            );
          },
          child: const Text('Allow'),
        )
      ],
    );
  }
}
