import 'package:my_flutter_app/models/word_model.dart';

abstract class LessonState {}

class LessonInitial extends LessonState {}

class LessonLoading extends LessonState {}

class LessonError extends LessonState {
  final String message;
  LessonError(this.message);
}

class LessonFinished extends LessonState {}

/// الحالة الرئيسية
class LessonLoaded extends LessonState {
  final List<WordModel> words;
  final int currentIndex;
  final int totalWords;
  final String lessonId; // ⬅️ جديد، باش نبعثه للباك وقت finish

  LessonLoaded(this.words, this.currentIndex, {required this.lessonId})
    : totalWords = words.length;

  WordModel get currentWord => words[currentIndex];

  bool get isLast => currentIndex + 1 >= totalWords;

  LessonLoaded copyWith({
    List<WordModel>? words,
    int? currentIndex,
    String? lessonId,
  }) {
    return LessonLoaded(
      words ?? this.words,
      currentIndex ?? this.currentIndex,
      lessonId: lessonId ?? this.lessonId,
    );
  }
}

/// نفس Loaded لكن يزيد progressData (اختياري)
class LessonLoadedExtended extends LessonState {
  final List<WordModel> words;
  final int currentIndex;
  final Map<String, dynamic> progressData;
  final String lessonId; // ⬅️ جديد

  LessonLoadedExtended(
    this.words,
    this.currentIndex,
    this.progressData, {
    required this.lessonId,
  });

  WordModel get currentWord => words[currentIndex];

  bool get isLast => currentIndex + 1 >= words.length;

  LessonLoadedExtended copyWith({
    List<WordModel>? words,
    int? currentIndex,
    Map<String, dynamic>? progressData,
    String? lessonId,
  }) {
    return LessonLoadedExtended(
      words ?? this.words,
      currentIndex ?? this.currentIndex,
      progressData ?? this.progressData,
      lessonId: lessonId ?? this.lessonId,
    );
  }
}

/// نتيجة إنهاء الدرس
class LessonResultState extends LessonState {
  final int score;
  final String feedback;
  final Map<String, dynamic>? next; // {exists, id, ...} لو حبيت تستعملها
  LessonResultState(this.score, this.feedback, {this.next});
}
