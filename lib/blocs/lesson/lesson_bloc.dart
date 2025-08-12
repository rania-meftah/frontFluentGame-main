import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/lesson_repository.dart';
import '../../models/word_model.dart';
import 'lesson_event.dart';
import 'lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final LessonRepository repository;

  LessonBloc(this.repository) : super(LessonInitial()) {
    on<LoadLessonContent>(_onLoadContent);
    on<NextLessonWord>(_onNext);
    on<RepeatPreviousWord>(_onRepeat);
    on<RepeatSpecificWord>(_onRepeatSpecific);
    on<FinishLessonEvent>(_onFinish);
    on<ResetLessonScore>(_onResetScore);
    on<ResetScoreAndReloadLesson>(_onResetAndReload);
  }

  /// Nouveau chargement (par lessonId si fourni, sinon "next")
  Future<void> _onLoadContent(
    LoadLessonContent event,
    Emitter<LessonState> emit,
  ) async {
    emit(LessonLoading());
    try {
      final map = await repository.fetchLessonContent(
        domainId: event.domainId,
        lessonId: event.lessonId,
      );
      final words = map['words'] as List<WordModel>;
      final lesson = map['lesson'] as Map<String, dynamic>;
      final lessonId = (lesson['id'] as String?) ?? '';

      emit(LessonLoaded(words, 0, lessonId: lessonId));
    } catch (e) {
      emit(LessonError("Erreur chargement : $e"));
    }
  }

  /// Mot suivant — يدعم LessonLoaded و LessonLoadedExtended
  void _onNext(NextLessonWord event, Emitter<LessonState> emit) {
    final s = state;
    if (s is LessonLoaded) {
      if (!s.isLast) {
        emit(s.copyWith(currentIndex: s.currentIndex + 1));
      } else {
        emit(LessonFinished());
      }
    } else if (s is LessonLoadedExtended) {
      if (!s.isLast) {
        emit(s.copyWith(currentIndex: s.currentIndex + 1));
      } else {
        emit(LessonFinished());
      }
    }
  }

  /// Mot précédent — يدعم الحالتين
  void _onRepeat(RepeatPreviousWord event, Emitter<LessonState> emit) {
    final s = state;
    if (s is LessonLoaded) {
      final prevIndex = (s.currentIndex > 0) ? s.currentIndex - 1 : 0;
      emit(s.copyWith(currentIndex: prevIndex));
    } else if (s is LessonLoadedExtended) {
      final prevIndex = (s.currentIndex > 0) ? s.currentIndex - 1 : 0;
      emit(s.copyWith(currentIndex: prevIndex));
    }
  }

  /// Répéter un mot précis — يدعم الحالتين
  void _onRepeatSpecific(RepeatSpecificWord event, Emitter<LessonState> emit) {
    final s = state;
    if (s is LessonLoaded) {
      final idx = s.words.indexWhere((w) => w.id == event.word.id);
      emit(s.copyWith(currentIndex: idx != -1 ? idx : s.currentIndex));
    } else if (s is LessonLoadedExtended) {
      final idx = s.words.indexWhere((w) => w.id == event.word.id);
      emit(s.copyWith(currentIndex: idx != -1 ? idx : s.currentIndex));
    }
  }

  /// Terminer la leçon
  Future<void> _onFinish(
    FinishLessonEvent event,
    Emitter<LessonState> emit,
  ) async {
    emit(LessonLoading());
    try {
      final result = await repository.finishLesson(
        domainId: event.domainId,
        lessonId: event.lessonId,
        words: event.words,
      );
      emit(
        LessonResultState(
          result['score'] as int? ?? 0,
          result['feedback'] as String? ?? '',
          next: result['next'] as Map<String, dynamic>?,
        ),
      );
    } catch (e) {
      emit(LessonError("Erreur soumission : $e"));
    }
  }

  /// Reset du score
  Future<void> _onResetScore(
    ResetLessonScore event,
    Emitter<LessonState> emit,
  ) async {
    try {
      await repository.resetLessonScore(lessonId: event.lessonId);
    } catch (e) {
      emit(LessonError("Erreur réinitialisation score : $e"));
    }
  }

  /// Reset + reload (Play Again)
  Future<void> _onResetAndReload(
    ResetScoreAndReloadLesson event,
    Emitter<LessonState> emit,
  ) async {
    emit(LessonLoading());
    try {
      // 1) Reset
      await repository.resetLessonScore(lessonId: event.lessonId);

      // 2) Reload
      final map = await repository.fetchLessonContent(
        domainId: event.domainId,
        lessonId: event.lessonId,
      );
      final words = map['words'] as List<WordModel>;
      final lesson = map['lesson'] as Map<String, dynamic>;
      final lessonId = (lesson['id'] as String?) ?? '';

      // 3) Progress global (اختياري)
      final progressData = await repository.getChildProgress();

      // 4) Retour
      emit(LessonLoadedExtended(words, 0, progressData, lessonId: lessonId));
    } catch (e) {
      emit(LessonError("Erreur lors du reset : $e"));
    }
  }
}
