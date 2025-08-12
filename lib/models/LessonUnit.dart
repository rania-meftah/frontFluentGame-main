class LessonUnit {
  final String id; // <- String (ObjectId)
  final String title;
  final String image;
  final bool isUnlocked;
  final bool isCompleted;
  final int order;

  LessonUnit({
    required this.id,
    required this.title,
    required this.image,
    this.isUnlocked = false,
    this.isCompleted = false,
    required this.order,
  });

  LessonUnit copyWith({bool? isUnlocked, bool? isCompleted}) {
    return LessonUnit(
      id: id,
      title: title,
      image: image,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isCompleted: isCompleted ?? this.isCompleted,
      order: order,
    );
  }

  factory LessonUnit.fromJson(Map<String, dynamic> json) {
    final ord = (json['order'] as num?)?.toInt() ?? 0;
    return LessonUnit(
      id: (json['id'] ?? json['_id']).toString(),
      title: (json['title'] as String?) ?? 'Lesson $ord',
      image: (json['image'] as String?) ?? 'assets/images/cat_next.png',
      isUnlocked: json['isUnlocked'] == true,
      isCompleted: json['isCompleted'] == true,
      order: ord,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'image': image,
    'isUnlocked': isUnlocked,
    'isCompleted': isCompleted,
    'order': order,
  };
}
