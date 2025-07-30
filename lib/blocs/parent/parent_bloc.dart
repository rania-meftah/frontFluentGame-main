import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/parent/parent_event.dart';
import 'package:my_flutter_app/blocs/parent/parent_state.dart';
import 'package:my_flutter_app/repositories/parent_repository.dart';

class ParentBloc extends Bloc<ParentEvent, ParentState> {
  final ParentRepository repository;

  ParentBloc(this.repository) : super(ParentInitial()) {
    on<LoadParentData>((event, emit) async {
      emit(ParentLoading());
      try {
        final parent = await repository.getParentProfile(
          event.parentId,
          event.token,
        );
        final children = await repository.getChildren(
          event.parentId,
          event.token,
        );
        emit(ParentLoaded(parent, children));
      } catch (e) {
        emit(ParentError("Erreur : ${e.toString()}"));
      }
    });

    on<UpdateParentEvent>((event, emit) async {
      emit(ParentLoading());
      try {
        final updatedParent = await repository.updateParentProfile(
          parentId: event.parentId,
          token: event.token,
          name: event.name,
          email: event.email,
          phone: event.phone,
        );
        final children = await repository.getChildren(
          event.parentId,
          event.token,
        );
        emit(ParentLoaded(updatedParent, children));
      } catch (e) {
        emit(ParentError("Erreur lors de la mise à jour : ${e.toString()}"));
      }
    });
  }
}
