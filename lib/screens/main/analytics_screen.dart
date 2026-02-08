// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:provider/provider.dart';
// import 'package:aevo_app/providers/tasks_provider.dart';
// import 'package:aevo_app/providers/todos_provider.dart';
// import 'package:aevo_app/providers/meetings_provider.dart';
// import 'package:intl/intl.dart';

// class AnalyticsScreen extends StatelessWidget {
//   const AnalyticsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final tasks = context.watch<TasksProvider>().tasks;
//     final todos = context.watch<TodosProvider>().items;
//     final meetings = context.watch<MeetingsProvider>().meetings;

//     final now = DateTime.now();
//     final start = now.subtract(const Duration(days: 13));
//     final days = List.generate(14, (i) => DateTime(start.year, start.month, start.day + i));
//     final fmt = DateFormat('MMMd');

//     // Aggregate counts per day
//     Map<String, int> completedPerDay = {for (final d in days) fmt.format(d): 0};
//     for (final t in tasks) {
//       final when = t.updatedAt ?? t.createdAt;
//       if (t.completed && when.isAfter(start.subtract(const Duration(days: 1)))) {
//         final key = fmt.format(DateTime(when.year, when.month, when.day));
//         if (completedPerDay.containsKey(key)) {
//           completedPerDay[key] = (completedPerDay[key] ?? 0) + 1;
//         }
//       }
//     }

//     // Streak approximation: consecutive days with any completion
//     int streak = 0;
//     for (int i = days.length - 1; i >= 0; i--) {
//       if ((completedPerDay[fmt.format(days[i])] ?? 0) > 0) {
//         streak += 1;
//       } else {
//         break;
//       }
//     }

//     return Scaffold(
//       appBar: AppBar(title: const Text('Analytics')),
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.all(20),
//           children: [
//             Text('Goal Completion Trend', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 12),
//             AspectRatio(
//               aspectRatio: 1.8,
//               child: LineChart(
//                 LineChartData(
//                   gridData: const FlGridData(show: false),
//                   titlesData: FlTitlesData(
//                     rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                     topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                     leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         interval: 3,
//                         getTitlesWidget: (v, meta) {
//                           final idx = v.toInt();
//                           if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
//                           return Padding(
//                             padding: const EdgeInsets.only(top: 4),
//                             child: Text(fmt.format(days[idx]), style: const TextStyle(fontSize: 10)),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   lineBarsData: [
//                     LineChartBarData(
//                       isCurved: true,
//                       color: Theme.of(context).colorScheme.primary,
//                       barWidth: 3,
//                       dotData: const FlDotData(show: false),
//                       spots: [
//                         for (int i = 0; i < days.length; i++)
//                           FlSpot(i.toDouble(), (completedPerDay[fmt.format(days[i])] ?? 0).toDouble())
//                       ],
//                     )
//                   ],
//                   minX: 0,
//                   maxX: (days.length - 1).toDouble(),
//                 ),
//               ),
//             ).animate().fadeIn(duration: 400.ms, curve: Curves.easeOut),
//             const SizedBox(height: 24),

//             Row(
//               children: [
//                 Expanded(child: _smallCard(context, 'Active Streak', '$streak days', Icons.local_fire_department, Theme.of(context).colorScheme.secondary)),
//                 const SizedBox(width: 12),
//                 Expanded(child: _smallCard(context, 'Upcoming Meetings', meetings.length.toString(), Icons.event, Theme.of(context).colorScheme.tertiary)),
//               ],
//             ).animate().fadeIn(duration: 400.ms).move(begin: const Offset(0, 8), end: Offset.zero, curve: Curves.easeOut),

//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 Expanded(child: _smallCard(context, 'To‑Dos', todos.length.toString(), Icons.check_box_outlined, Theme.of(context).colorScheme.primaryContainer)),
//                 const SizedBox(width: 12),
//                 Expanded(child: _smallCard(context, 'Tasks Completed (14d)', completedPerDay.values.fold<int>(0, (a, b) => a + b).toString(), Icons.task_alt, Theme.of(context).colorScheme.primaryContainer)),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _smallCard(BuildContext context, String title, String value, IconData icon, Color color) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(color: color.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
//               child: Icon(icon, color: Theme.of(context).colorScheme.primary),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
//                   const SizedBox(height: 4),
//                   Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
//                 ],
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
