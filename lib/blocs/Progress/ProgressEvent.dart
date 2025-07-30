abstract class ProgressEvent {}

class LoadProgress extends ProgressEvent {}

class CompleteCurrentLesson extends ProgressEvent {
  final int currentLesson;
  CompleteCurrentLesson(this.currentLesson);
}
