class Task {
  final String id; // UUID
  final String title;
  final String? description;
  final bool completed;
  final int priority; // 1=low,2=medium,3=high
  final DateTime createdAt;
  final DateTime? dueAt;
  final DateTime? updatedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.completed = false,
    this.priority = 2,
    DateTime? createdAt,
    this.dueAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? completed,
    int? priority,
    DateTime? createdAt,
    DateTime? dueAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueAt: dueAt ?? this.dueAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Firebase serialization
  Map<String, Object?> toFirebaseMap() {
    return {
      'title': title,
      'description': description,
      'completed': completed,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'dueAt': dueAt?.toIso8601String(),
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static Task fromFirebaseMap(String id, Map<dynamic, dynamic> map) {
    String? getString(dynamic v) => v?.toString();
    DateTime? parseDate(String? s) => s == null ? null : DateTime.tryParse(s);

    return Task(
      id: id,
      title: map['title'] as String? ?? '',
      description: getString(map['description']),
      completed: map['completed'] as bool? ?? false,
      priority: map['priority'] as int? ?? 2,
      createdAt: parseDate(getString(map['createdAt'])) ?? DateTime.now(),
      dueAt: parseDate(getString(map['dueAt'])),
      updatedAt: parseDate(getString(map['updatedAt'])),
    );
  }
}
