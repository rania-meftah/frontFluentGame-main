import 'package:equatable/equatable.dart';

abstract class ProgressEvent extends Equatable {
  const ProgressEvent();
  @override
  List<Object?> get props => [];
}

class LoadProgress extends ProgressEvent {
  final String domainId;
  const LoadProgress(this.domainId);
  @override
  List<Object?> get props => [domainId];
}

class CompleteCurrentLesson extends ProgressEvent {
  final String lessonId; // String (ObjectId)
  const CompleteCurrentLesson(this.lessonId);
  @override
  List<Object?> get props => [lessonId];
}

class RefreshProgress extends ProgressEvent {
  final String domainId;
  const RefreshProgress(this.domainId);
  @override
  List<Object?> get props => [domainId];
}
