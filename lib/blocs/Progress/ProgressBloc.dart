import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressEvent.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressState.dart';
import 'package:my_flutter_app/models/LessonUnit.dart';
import 'package:my_flutter_app/repositories/lesson_repository.dart';

class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final LessonRepository repo;

  ProgressBloc(this.repo) : super(ProgressInitial()) {
    on<LoadProgress>(_onLoad);
    on<RefreshProgress>(_onLoad);
    on<CompleteCurrentLesson>(_onComplete);
  }

  Future<void> _onLoad(ProgressEvent event, Emitter<ProgressState> emit) async {
    final String domainId =
        (event is LoadProgress)
            ? event.domainId
            : (event as RefreshProgress).domainId;

    emit(ProgressLoading());
    try {
      // récupère la roadmap backend -> List<LessonUnit> (id = String, image rempli)
      final lessons = await repo.getLessonsByDomain(domainId);
      // si aucune n’est débloquée côté backend, débloque la première par sécurité
      final anyUnlocked = lessons.any((l) => l.isUnlocked);
      final fixed =
          (!anyUnlocked && lessons.isNotEmpty)
              ? [lessons.first.copyWith(isUnlocked: true), ...lessons.skip(1)]
              : lessons;
      emit(ProgressLoaded(domainId: domainId, lessons: fixed));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  Future<void> _onComplete(
    CompleteCurrentLesson event,
    Emitter<ProgressState> emit,
  ) async {
    if (state is! ProgressLoaded) return;
    final current = state as ProgressLoaded;

    // copie triée par order
    final sorted = [...current.lessons]
      ..sort((a, b) => a.order.compareTo(b.order));

    // trouve la leçon par id (String)
    final idx = sorted.indexWhere(
      (l) => l.id.toString() == event.lessonId.toString(),
    );
    if (idx == -1) {
      emit(ProgressLoaded(domainId: current.domainId, lessons: sorted));
      return;
    }

    // marque complétée
    sorted[idx] = sorted[idx].copyWith(isCompleted: true);

    // débloque la suivante (par order)
    if (idx + 1 < sorted.length) {
      sorted[idx + 1] = sorted[idx + 1].copyWith(isUnlocked: true);
    }

    emit(ProgressLoaded(domainId: current.domainId, lessons: sorted));

    // (Optionnel, pour rester parfaitement synchro backend)
    // Recharge depuis le backend:
    // add(RefreshProgress(current.domainId));
  }
}
