import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aevo_app/models/task.dart';
import 'package:aevo_app/models/todo_item.dart';
import 'package:aevo_app/providers/tasks_provider.dart';
import 'package:aevo_app/providers/todos_provider.dart';

/// Tasks screen with provider-backed CRUD and completion tracking
class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Header with tabs
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Tasks',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const TabBar(
                          isScrollable: true,
                          tabs: [
                            Tab(text: 'Tasks'),
                            Tab(text: 'To-Do'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Tab views
              Expanded(
                child: TabBarView(
                  children: [
                    _TasksTab(
                        onAddTask: () => _showAddOrEditTaskDialog(context)),
                    _TodosTab(onAddTodo: () => _showAddTodoDialog(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) {
            final tabController = DefaultTabController.of(context);
            return FloatingActionButton(
              onPressed: () {
                if (tabController.index == 0) {
                  _showAddOrEditTaskDialog(context);
                } else {
                  _showAddTodoDialog(context);
                }
              },
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddTodoDialog(BuildContext context,
      {TodoItem? item}) async {
    final titleController = TextEditingController(text: item?.title ?? '');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Add To-Do' : 'Edit To-Do'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final p = context.read<TodosProvider>();
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                if (item == null) {
                  await p.add(title);
                } else {
                  await p.rename(item, title);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(item == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddOrEditTaskDialog(BuildContext context,
      {Task? task}) async {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descController = TextEditingController(text: task?.description ?? '');
    int priority = task?.priority ?? 2;
    DateTime? dueAt = task?.dueAt;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(task == null ? 'Add Task' : 'Edit Task'),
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
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: priority,
                        decoration:
                            const InputDecoration(labelText: 'Priority'),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('Low')),
                          DropdownMenuItem(value: 2, child: Text('Medium')),
                          DropdownMenuItem(value: 3, child: Text('High')),
                        ],
                        onChanged: (v) => priority = v ?? 2,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final now = DateTime.now();
                          final selected = await showDatePicker(
                            context: context,
                            initialDate: dueAt ?? now,
                            firstDate: DateTime(now.year - 1),
                            lastDate: DateTime(now.year + 2),
                          );
                          if (selected != null) {
                            dueAt = selected;
                          }
                        },
                        icon: const Icon(Icons.event_outlined),
                        label: Text(dueAt == null
                            ? 'Pick due date'
                            : '${dueAt!.year}-${dueAt!.month}-${dueAt!.day}'),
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
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final provider = context.read<TasksProvider>();
                if (task == null) {
                  await provider.addTask(
                    title: titleController.text.trim(),
                    description: descController.text.trim().isEmpty
                        ? null
                        : descController.text.trim(),
                    priority: priority,
                    dueAt: dueAt,
                  );
                } else {
                  await provider.editTask(
                    task,
                    title: titleController.text.trim(),
                    description: descController.text.trim().isEmpty
                        ? null
                        : descController.text.trim(),
                    priority: priority,
                    dueAt: dueAt,
                  );
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(task == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}

class _TasksTab extends StatelessWidget {
  final VoidCallback onAddTask;
  const _TasksTab({required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    return Consumer<TasksProvider>(
      builder: (context, tasksProvider, _) {
        if (tasksProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        final tasks = tasksProvider.tasks;
        if (tasks.isEmpty) {
          return const _EmptyState(
            icon: Icons.task_alt,
            title: 'No tasks yet!',
            hint: 'Use the + button to add a task',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return _TaskCard(
              task: task,
              onToggle: () async {
                final wasIncomplete = !task.completed;
                await context.read<TasksProvider>().toggleComplete(task);
                if (wasIncomplete && context.mounted) {
                  _showHappyOverlay(context);
                }
              },
              onEdit: () =>
                  (context.findAncestorWidgetOfExactType<TasksScreen>()
                          as TasksScreen)
                      ._showAddOrEditTaskDialog(context, task: task),
              onDelete: () => context.read<TasksProvider>().deleteTask(task),
            );
          },
        );
      },
    );
  }
}

void _showHappyOverlay(BuildContext context) {
  final overlay = Overlay.of(context);

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) {
      return Positioned.fill(
        child: IgnorePointer(
          ignoring: true,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: const Text('😊', style: TextStyle(fontSize: 96)),
                )
                    .animate()
                    .scale(
                        begin: const Offset(0.2, 0.2),
                        end: const Offset(1, 1),
                        duration: 350.ms,
                        curve: Curves.easeOutBack)
                    .then()
                    .slideY(
                        begin: -0.05,
                        end: 0,
                        duration: 300.ms,
                        curve: Curves.easeOut)
                    .then(delay: 200.ms)
                    .fadeOut(duration: 300.ms),
              ),
            ],
          ),
        ),
      );
    },
  );

  overlay.insert(entry);
  Future.delayed(1.seconds, () => entry.remove());
}

class _TodosTab extends StatelessWidget {
  final VoidCallback onAddTodo;
  const _TodosTab({required this.onAddTodo});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodosProvider>(
      builder: (context, todosProvider, _) {
        if (todosProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = todosProvider.items;
        if (items.isEmpty) {
          return const _EmptyState(
            icon: Icons.check_box_outlined,
            title: 'No to-dos yet!',
            hint: 'Use the + button to add a to-do',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Checkbox(
                  value: item.completed,
                  onChanged: (_) => context.read<TodosProvider>().toggle(item),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    decoration:
                        item.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      await (context
                                  .findAncestorWidgetOfExactType<TasksScreen>()
                              as TasksScreen)
                          ._showAddTodoDialog(context, item: item);
                    } else if (value == 'delete') {
                      await context.read<TodosProvider>().remove(item);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard(
      {required this.task,
      required this.onToggle,
      required this.onEdit,
      required this.onDelete});
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    Color priorityColor;
    switch (task.priority) {
      case 3:
        priorityColor = Colors.red;
        break;
      case 2:
        priorityColor = Colors.orange;
        break;
      default:
        priorityColor = Colors.blue;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Checkbox(
                value: task.completed,
                onChanged: (_) => onToggle(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration:
                            task.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if ((task.description ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.6),
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  Container(
                    width: 8,
                    height: 40,
                    decoration: BoxDecoration(
                      color: priorityColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.title, required this.hint});
  final IconData icon;
  final String title;
  final String hint;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            hint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }
}
