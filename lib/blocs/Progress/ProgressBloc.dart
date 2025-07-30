import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressEvent.dart';
import 'package:my_flutter_app/blocs/Progress/ProgressState.dart';
import 'package:my_flutter_app/models/LessonUnit.dart';

class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  ProgressBloc() : super(ProgressInitial()) {
    on<LoadProgress>((event, emit) {
      final lessons = [
        LessonUnit(
          id: 0,
          title: "Unité 1",
          image: "assets/images/bear_1.png",
          isUnlocked: true,
        ),
        LessonUnit(id: 1, title: "Unité 2", image: "assets/images/bear_2.png"),
        LessonUnit(id: 2, title: "Unité 3", image: "assets/images/bear_3.png"),
        LessonUnit(id: 3, title: "Unité 4", image: "assets/images/bear_4.png"),
        LessonUnit(id: 4, title: "Unité 5", image: "assets/images/bear_5.png"),
      ];
      emit(ProgressLoaded(lessons));
    });

    on<CompleteCurrentLesson>((event, emit) {
      if (state is ProgressLoaded) {
        final currentLessons = (state as ProgressLoaded).lessons;

        final updated =
            currentLessons.map((lesson) {
              if (lesson.id == event.currentLesson) {
                return lesson.copyWith(isCompleted: true);
              } else if (lesson.id == event.currentLesson + 1) {
                return lesson.copyWith(isUnlocked: true);
              }
              return lesson;
            }).toList();

        emit(ProgressLoaded(updated));
      }
    });
  }
}
