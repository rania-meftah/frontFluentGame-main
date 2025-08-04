import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/lesson_repository.dart';
import 'lesson_event.dart';
import 'lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final LessonRepository repository;

  LessonBloc(this.repository) : super(LessonInitial()) {
    on<LoadLessonWords>(_onLoad);
    on<NextLessonWord>(_onNext);
    on<RepeatPreviousWord>(_onRepeat);
    on<RepeatSpecificWord>(_onRepeatSpecific);
    on<FinishLessonEvent>(_onFinish);
    on<ResetLessonScore>(_onResetScore);
    on<ResetScoreAndReloadLesson>(_onResetAndReload);
  }

  Future<void> _onLoad(LoadLessonWords event, Emitter<LessonState> emit) async {
    emit(LessonLoading());
    try {
      final words = await repository.fetchLessonWords(
        event.domainId,
        event.lessonNumber,
      );
      emit(
        LessonLoaded(words, 0),
      ); // ✅ totalWords sera calculé automatiquement dans le state
    } catch (e) {
      emit(LessonError("Erreur chargement : $e"));
    }
  }

  void _onNext(NextLessonWord event, Emitter<LessonState> emit) {
    if (state is LessonLoaded) {
      final loaded = state as LessonLoaded;
      if (!loaded.isLast) {
        emit(LessonLoaded(loaded.words, loaded.currentIndex + 1));
      } else {
        emit(LessonFinished());
      }
    }
  }

  void _onRepeat(RepeatPreviousWord event, Emitter<LessonState> emit) {
    if (state is LessonLoaded) {
      final loaded = state as LessonLoaded;
      final prevIndex = (loaded.currentIndex > 0) ? loaded.currentIndex - 1 : 0;
      emit(LessonLoaded(loaded.words, prevIndex));
    }
  }

  void _onRepeatSpecific(RepeatSpecificWord event, Emitter<LessonState> emit) {
    if (state is LessonLoaded) {
      final loaded = state as LessonLoaded;
      final index = loaded.words.indexWhere((w) => w.id == event.word.id);
      emit(
        LessonLoaded(loaded.words, index != -1 ? index : loaded.currentIndex),
      );
    }
  }

  Future<void> _onFinish(
    FinishLessonEvent event,
    Emitter<LessonState> emit,
  ) async {
    emit(LessonLoading());
    try {
      final result = await repository.finishLesson(
        event.wordResults,
        event.domainId,
        event.lessonNumber,
      );
      emit(LessonResultState(result['score'], result['feedback']));
    } catch (e) {
      emit(LessonError("Erreur soumission : $e"));
    }
  }

  Future<void> _onResetScore(
    ResetLessonScore event,
    Emitter<LessonState> emit,
  ) async {
    try {
      await repository.resetLessonScore(event.domainId, event.lessonNumber);
    } catch (e) {
      emit(LessonError("Erreur réinitialisation score : $e"));
    }
  }

  Future<void> _onResetAndReload(
    ResetScoreAndReloadLesson event,
    Emitter<LessonState> emit,
  ) async {
    emit(LessonLoading());
    try {
      await repository.resetLessonScore(event.domainId, event.lessonNumber);
      final words = await repository.fetchLessonWords(
        event.domainId,
        event.lessonNumber,
      );
      final progressData = await repository.getChildProgress();
      emit(LessonLoadedExtended(words, 0, progressData));
    } catch (e) {
      emit(LessonError("Erreur lors du reset : $e"));
    }
  }
}
