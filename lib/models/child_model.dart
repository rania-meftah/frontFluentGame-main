class LanguageProgress {
  final String languageId;

  LanguageProgress({required this.languageId});

  factory LanguageProgress.fromJson(Map<String, dynamic> json) {
    final lang = json['language'];
    return LanguageProgress(
      languageId: lang is String ? lang : lang['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'language': languageId};
}

class CompletedLesson {
  final String lessonId;
  final int? score;
  final DateTime completedAt;

  CompletedLesson({
    required this.lessonId,
    this.score,
    required this.completedAt,
  });

  factory CompletedLesson.fromJson(Map<String, dynamic> json) {
    return CompletedLesson(
      lessonId:
          json['lesson'] is String ? json['lesson'] : json['lesson']['_id'],
      score: json['score'],
      completedAt: DateTime.parse(json['completedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    'lesson': lessonId,
    'score': score,
    'completedAt': completedAt.toIso8601String(),
  };
}

class ChildModel {
  final String id;
  final String name;
  final int age;
  final bool isFirstLogin;
  final List<LanguageProgress> languageProgress;
  final String? avatar;

  final String? currentLanguage;
  final String? currentDomain;
  final String? currentLevel;

  final List<CompletedLesson> completedLessons;

  ChildModel({
    required this.id,
    required this.name,
    required this.age,
    required this.isFirstLogin,
    required this.languageProgress,
    this.avatar,
    this.currentLanguage,
    this.currentDomain,
    this.currentLevel,
    this.completedLessons = const [],
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    var lpList = <LanguageProgress>[];
    if (json['languageProgress'] != null) {
      lpList =
          (json['languageProgress'] as List)
              .map((e) => LanguageProgress.fromJson(e))
              .toList();
    }

    var lessonList = <CompletedLesson>[];
    if (json['completedLessons'] != null) {
      lessonList =
          (json['completedLessons'] as List)
              .map((e) => CompletedLesson.fromJson(e))
              .toList();
    }

    return ChildModel(
      id: json['_id'],
      name: json['name'],
      age: json['age'] ?? 0,
      isFirstLogin: json['isFirstLogin'] ?? true,
      languageProgress: lpList,
      avatar: json['avatar'],
      currentLanguage:
          json['currentLanguage'] is Map
              ? json['currentLanguage']['_id']
              : json['currentLanguage'],
      currentDomain:
          json['currentDomain'] is Map
              ? json['currentDomain']['_id']
              : json['currentDomain'],
      currentLevel: json['currentLevel'],
      completedLessons: lessonList,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'isFirstLogin': isFirstLogin,
    'languageProgress': languageProgress.map((e) => e.toJson()).toList(),
    'avatar': avatar,
    'currentLanguage': currentLanguage,
    'currentDomain': currentDomain,
    'currentLevel': currentLevel,
    'completedLessons': completedLessons.map((e) => e.toJson()).toList(),
  };

  String? get selectedLanguageId =>
      languageProgress.isNotEmpty ? languageProgress[0].languageId : null;
}
