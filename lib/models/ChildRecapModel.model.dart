import 'package:my_flutter_app/models/TestRecap.dart';

class ChildRecapModel {
  final String id; // ID unique de l'enfant
  final String name;
  final int age;
  final String? avatar;
  final String language;
  final int score;
  final String level;
  final String feedback;

  /// Le récap des leçons terminées (avec résultats par mot)
  final List<CompletedLesson> completedLessons;

  /// Récap global des mots (si tu en as un à plat)
  final List<WordResult> wordResults;

  ChildRecapModel({
    required this.id,
    required this.name,
    required this.age,
    this.avatar,
    required this.language,
    required this.score,
    required this.level,
    required this.feedback,
    required this.completedLessons,
    required this.wordResults,
  });

  factory ChildRecapModel.fromJson(Map<String, dynamic> json) {
    return ChildRecapModel(
      id: (json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      age: _asInt(json['age']),
      avatar: json['avatar']?.toString(),
      language: (json['language'] ?? '').toString(),
      score: _asInt(json['score']),
      level: (json['level'] ?? '').toString(),
      feedback: (json['feedback'] ?? '').toString(),
      completedLessons:
          ((json['completedLessons'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(CompletedLesson.fromJson)
              .toList(),
      wordResults:
          ((json['wordResults'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(WordResult.fromJson)
              .toList(),
    );
  }
}

/// Une leçon terminée + ses résultats par mot
class CompletedLesson {
  final String lessonId;
  final String? domain;
  final int? score;
  final DateTime completedAt;
  final List<LessonWordResult> wordResults;

  CompletedLesson({
    required this.lessonId,
    this.domain,
    this.score,
    required this.completedAt,
    required this.wordResults,
  });

  factory CompletedLesson.fromJson(Map<String, dynamic> json) {
    return CompletedLesson(
      lessonId: (json['lessonId'] ?? '').toString(),
      domain: json['domain']?.toString(),
      score: json['score'] == null ? null : _asInt(json['score']),
      completedAt: _asDateTime(json['completedAt']),
      wordResults:
          ((json['wordResults'] as List?) ?? [])
              .whereType<Map<String, dynamic>>()
              .map(LessonWordResult.fromJson)
              .toList(),
    );
  }
}

/// Résultat d’un mot dans une leçon donnée
class LessonWordResult {
  final String word;
  final int accuracy;

  LessonWordResult({required this.word, required this.accuracy});

  factory LessonWordResult.fromJson(Map<String, dynamic> json) {
    return LessonWordResult(
      word: (json['word'] ?? '').toString(),
      accuracy: _asInt(json['accuracy']),
    );
  }
}

/// -------- Helpers sûrs de parsing --------
int _asInt(dynamic v, {int fallback = 0}) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

DateTime _asDateTime(dynamic v) {
  if (v is DateTime) return v;
  if (v is int) {
    // support millis since epoch
    return DateTime.fromMillisecondsSinceEpoch(v);
  }
  if (v is String && v.isNotEmpty) {
    // support ISO string
    return DateTime.tryParse(v) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  // valeur par défaut si absent
  return DateTime.fromMillisecondsSinceEpoch(0);
}
