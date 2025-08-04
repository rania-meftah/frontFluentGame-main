import 'package:my_flutter_app/models/TestRecap.dart';

class ChildRecapModel {
  final String name;
  final int age;
  final String? avatar;
  final String language;
  final int score;
  final String level;
  final String feedback;
  final int completedLessonsCount;
  final List<WordResult> wordResults;

  ChildRecapModel({
    required this.name,
    required this.age,
    this.avatar,
    required this.language,
    required this.score,
    required this.level,
    required this.feedback,
    required this.completedLessonsCount,
    required this.wordResults,
  });

  factory ChildRecapModel.fromJson(Map<String, dynamic> json) {
    return ChildRecapModel(
      name: json['name'],
      age: json['age'],
      avatar: json['avatar'],
      language: json['language'],
      score: json['score'],
      level: json['level'],
      feedback: json['feedback'],
      completedLessonsCount: json['completedLessonsCount'] ?? 0,
      wordResults: List<WordResult>.from(
        (json['wordResults'] ?? []).map((w) => WordResult.fromJson(w)),
      ),
    );
  }
}
