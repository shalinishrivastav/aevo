class Meeting {
  final String id; // UUID
  final String title;
  final String? description;
  final DateTime startAt;
  final DateTime endAt;
  final String? location;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Meeting({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.description,
    this.location,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Meeting copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Meeting(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toFirebaseMap() {
    return {
      'title': title,
      'description': description,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt.toIso8601String(),
      'location': location,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };
  }

  static Meeting fromFirebaseMap(String id, Map<dynamic, dynamic> map) {
    String? getString(dynamic v) => v?.toString();
    DateTime? parseDate(String? s) => s == null ? null : DateTime.tryParse(s);

    return Meeting(
      id: id,
      title: map['title'] as String? ?? '',
      description: getString(map['description']),
      startAt: parseDate(getString(map['startAt'])) ?? DateTime.now(),
      endAt: parseDate(getString(map['endAt'])) ?? DateTime.now(),
      location: getString(map['location']),
      createdAt: parseDate(getString(map['createdAt'])) ?? DateTime.now(),
      updatedAt: parseDate(getString(map['updatedAt'])),
    );
  }
}
