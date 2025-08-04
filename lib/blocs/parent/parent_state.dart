import 'package:my_flutter_app/models/user_model.dart';
import 'package:my_flutter_app/models/child_model.dart';

abstract class ParentState {}

class ParentInitial extends ParentState {}

class ParentLoading extends ParentState {}

class ParentLoaded extends ParentState {
  final ParentModel parent;
  final List<ChildModel> children;

  ParentLoaded(this.parent, this.children);
}

class ParentError extends ParentState {
  final String message;

  ParentError(this.message);
}
