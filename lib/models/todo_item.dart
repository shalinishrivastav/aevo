class TodoItem {
  final String id; // UUID
  final String title;
  final bool completed;
  final DateTime createdAt;
  final DateTime? updatedAt;

  TodoItem({
    required this.id,
    required this.title,
    this.completed = false,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  TodoItem copyWith({
    String? id,
    String? title,
    bool? completed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toFirebaseMap() {
    return {
      'title': title,
      'completed': completed,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static TodoItem fromFirebaseMap(String id, Map<dynamic, dynamic> map) {
    String? getString(dynamic v) => v?.toString();
    DateTime? parseDate(String? s) => s == null ? null : DateTime.tryParse(s);

    return TodoItem(
      id: id,
      title: map['title'] as String? ?? '',
      completed: map['completed'] as bool? ?? false,
      createdAt: parseDate(getString(map['createdAt'])) ?? DateTime.now(),
      updatedAt: parseDate(getString(map['updatedAt'])),
    );
  }
}
