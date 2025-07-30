import '../../models/word_model.dart';

abstract class LessonState {}

class LessonInitial extends LessonState {}

class LessonLoading extends LessonState {}

class LessonLoaded extends LessonState {
  final List<WordModel> words;
  final int currentIndex;
  final int totalWords;

  LessonLoaded(this.words, this.currentIndex)
      : totalWords = words.length;

  WordModel get currentWord => words[currentIndex];

  // ✅ Meilleure condition (plus sûre)
  bool get isLast => currentIndex + 1 >= totalWords;
}

class LessonFinished extends LessonState {}

class LessonResultState extends LessonState {
  final int score;
  final String feedback;

  LessonResultState(this.score, this.feedback);
}

class LessonError extends LessonState {
  final String message;

  LessonError(this.message);
}

class LessonLoadedExtended extends LessonState {
  final List<WordModel> words;
  final int currentIndex;
  final Map<String, dynamic> progressData;

  LessonLoadedExtended(this.words, this.currentIndex, this.progressData);

  WordModel get currentWord => words[currentIndex];

  bool get isLast => currentIndex + 1 >= words.length;
}
