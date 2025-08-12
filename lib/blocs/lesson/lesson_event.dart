import 'package:my_flutter_app/models/word_model.dart';

abstract class LessonEvent {}

/// ✅ Charger une leçon complète (mots/phrases) par domainId + (optionnel) lessonId
class LoadLessonContent extends LessonEvent {
  final String domainId;
  final String? lessonId;
  LoadLessonContent({required this.domainId, this.lessonId});
}

class NextLessonWord extends LessonEvent {}

class RepeatPreviousWord extends LessonEvent {}

class RepeatSpecificWord extends LessonEvent {
  final WordModel word;
  RepeatSpecificWord(this.word);
}

/// ✅ Fin de leçon
class FinishLessonEvent extends LessonEvent {
  final List<WordModel> words; // résultats
  final String domainId;
  final String lessonId;

  FinishLessonEvent(this.words, this.domainId, this.lessonId);
}

/// ✅ Réinitialiser le score (Play Again)
class ResetLessonScore extends LessonEvent {
  final String lessonId;
  ResetLessonScore(this.lessonId);
}

/// ✅ Réinitialiser PUIS recharger — Play Again + Reload
class ResetScoreAndReloadLesson extends LessonEvent {
  final String lessonId;
  final String domainId;
  final String level; // (اختياري في الـUI)

  ResetScoreAndReloadLesson(this.lessonId, this.domainId, this.level);
}
