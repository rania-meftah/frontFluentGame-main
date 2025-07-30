class LessonUnit {
  final int id;
  final String title;
  final String image;
  final bool isUnlocked;
  final bool isCompleted;

  LessonUnit({
    required this.id,
    required this.title,
    required this.image,
    this.isUnlocked = false,
    this.isCompleted = false,
  });

  LessonUnit copyWith({bool? isUnlocked, bool? isCompleted}) {
    return LessonUnit(
      id: id,
      title: title,
      image: image,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
