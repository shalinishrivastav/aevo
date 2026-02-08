import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:aevo_app/models/meeting.dart';
import 'package:aevo_app/providers/meetings_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MeetingsProvider>();
    final meetings = provider.meetings;

    Map<DateTime, List<Meeting>> events = {};
    for (final m in meetings) {
      final day = DateTime(m.startAt.year, m.startAt.month, m.startAt.day);
      events.putIfAbsent(day, () => []).add(m);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Calendar',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => _showAddOrEditDialog(context),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),

            // Overview chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: _buildOverview(meetings),
            ),
            const SizedBox(height: 8),

            // Calendar widget (fixed height to avoid overflow across devices)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                height: 300,
                child: Card(
                  child: TableCalendar<Meeting>(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  eventLoader: (day) {
                    final key = DateTime(day.year, day.month, day.day);
                    return events[key] ?? [];
                  },
                  calendarStyle: const CalendarStyle(
                    markerDecoration: BoxDecoration(
                        color: Colors.purple, shape: BoxShape.circle),
                    outsideDaysVisible: false,
                    rowDecoration: BoxDecoration(),
                    todayDecoration: BoxDecoration(shape: BoxShape.circle),
                  ),
                  daysOfWeekHeight: 16,
                  rowHeight: 36,
                ),
                ),
              ),
            ),

            // Meetings list for selected day
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        for (final m in meetings.where((e) =>
                            _selectedDay == null ||
                            (e.startAt.year == _selectedDay!.year &&
                                e.startAt.month == _selectedDay!.month &&
                                e.startAt.day == _selectedDay!.day)))
                          _buildMeetingTile(context, m),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(List<Meeting> meetings) {
    final now = DateTime.now();
    bool isSameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final todayCount =
        meetings.where((m) => isSameDay(m.startAt, now)).length;
    final upcomingCount =
        meetings.where((m) => m.startAt.isAfter(now)).length;
    final weekEnd = now.add(const Duration(days: 7));
    final thisWeekCount = meetings
        .where((m) => m.startAt.isAfter(now) && m.startAt.isBefore(weekEnd))
        .length;

    Widget chip(IconData icon, String label) => Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Chip(
            avatar: Icon(icon, size: 16),
            label: Text(label),
          ),
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(Icons.today, 'Today: $todayCount'),
        chip(Icons.schedule, 'Upcoming: $upcomingCount'),
        chip(Icons.calendar_view_week, 'This week: $thisWeekCount'),
      ],
    );
  }

  Widget _buildMeetingTile(BuildContext context, Meeting m) {
    final timeRange =
        '${m.startAt.hour.toString().padLeft(2, '0')}:${m.startAt.minute.toString().padLeft(2, '0')} - '
        '${m.endAt.hour.toString().padLeft(2, '0')}:${m.endAt.minute.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title:
            Text(m.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(timeRange),
            if ((m.location ?? '').isNotEmpty) Text(m.location!),
            if ((m.description ?? '').isNotEmpty) Text(m.description!),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _showAddOrEditDialog(context, meeting: m);
            if (value == 'delete') context.read<MeetingsProvider>().remove(m);
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () => _showAddOrEditDialog(context, meeting: m),
      ),
    );
  }

  Future<void> _showAddOrEditDialog(BuildContext context,
      {Meeting? meeting}) async {
    final titleController = TextEditingController(text: meeting?.title ?? '');
    final descController =
        TextEditingController(text: meeting?.description ?? '');
    final locationController =
        TextEditingController(text: meeting?.location ?? '');
    DateTime startAt = meeting?.startAt ?? DateTime.now();
    DateTime endAt =
        meeting?.endAt ?? DateTime.now().add(const Duration(hours: 1));

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(meeting == null ? 'Add Meeting' : 'Edit Meeting'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: startAt,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (d == null) return;
                          final t = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(startAt));
                          if (t == null) return;
                          startAt = DateTime(
                              d.year, d.month, d.day, t.hour, t.minute);
                        },
                        child: Text(
                            'Start: ${startAt.toString().substring(0, 16)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: endAt,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (d == null) return;
                          final t = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(endAt));
                          if (t == null) return;
                          endAt = DateTime(
                              d.year, d.month, d.day, t.hour, t.minute);
                        },
                        child:
                            Text('End: ${endAt.toString().substring(0, 16)}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final p = context.read<MeetingsProvider>();
                if (meeting == null) {
                  await p.add(
                    title: titleController.text.trim(),
                    description: descController.text.trim().isEmpty
                        ? null
                        : descController.text.trim(),
                    startAt: startAt,
                    endAt: endAt,
                    location: locationController.text.trim().isEmpty
                        ? null
                        : locationController.text.trim(),
                  );
                } else {
                  await p.update(meeting.copyWith(
                    title: titleController.text.trim(),
                    description: descController.text.trim().isEmpty
                        ? null
                        : descController.text.trim(),
                    startAt: startAt,
                    endAt: endAt,
                    location: locationController.text.trim().isEmpty
                        ? null
                        : locationController.text.trim(),
                  ));
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(meeting == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}
