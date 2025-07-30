import 'package:my_flutter_app/models/LessonUnit.dart';

abstract class ProgressState {}

class ProgressInitial extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final List<LessonUnit> lessons;
  ProgressLoaded(this.lessons);
}
