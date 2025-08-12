import 'package:equatable/equatable.dart';
import 'package:my_flutter_app/models/LessonUnit.dart';

abstract class ProgressState extends Equatable {
  const ProgressState();
  @override
  List<Object?> get props => [];
}

class ProgressInitial extends ProgressState {}

class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final String domainId;
  final List<LessonUnit> lessons;
  const ProgressLoaded({required this.domainId, required this.lessons});

  @override
  List<Object?> get props => [domainId, lessons];
}

class ProgressError extends ProgressState {
  final String message;
  const ProgressError(this.message);
  @override
  List<Object?> get props => [message];
}
