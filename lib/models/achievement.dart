class Achievement {
  final String id;
  final String title;
  final String description;
  final bool earned;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.earned,
  });

  Achievement copyWith({bool? earned}) => Achievement(
        id: id,
        title: title,
        description: description,
        earned: earned ?? this.earned,
      );
}
