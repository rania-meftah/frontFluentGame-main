import 'package:my_flutter_app/models/word_model.dart';

abstract class LessonEvent {}

class LoadLessonWords extends LessonEvent {
  final String domainId;
  final int lessonNumber;
  final String level;

  LoadLessonWords(this.domainId, this.lessonNumber, this.level);
}

class NextLessonWord extends LessonEvent {}

class RepeatPreviousWord extends LessonEvent {}

class RepeatSpecificWord extends LessonEvent {
  final WordModel word;
  RepeatSpecificWord(this.word);
}

/// ✅ Fin de leçon
class FinishLessonEvent extends LessonEvent {
  final List<WordModel> wordResults;
  final String domainId;
  final int lessonNumber;

  FinishLessonEvent(this.wordResults, this.domainId, this.lessonNumber);
}

/// ✅ Réinitialiser le score de la leçon (Play Again) — version modifiée
class ResetLessonScore extends LessonEvent {
  final String domainId;
  final int lessonNumber;

  ResetLessonScore(this.domainId, this.lessonNumber);
}

/// ✅ Réinitialiser PUIS recharger — version modifiée
class ResetScoreAndReloadLesson extends LessonEvent {
  final String lessonId;
  final String domainId;
  final int lessonNumber;
  final String level;

  ResetScoreAndReloadLesson(
    this.lessonId,
    this.domainId,
    this.lessonNumber,
    this.level,
  );
}
