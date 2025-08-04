import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/children/children_event.dart';
import 'package:my_flutter_app/blocs/children/children_state.dart';
import 'package:my_flutter_app/repositories/children_repository.dart';

class ChildrenBloc extends Bloc<ChildrenEvent, ChildrenState> {
  final ChildrenRepository repository;

  ChildrenBloc(this.repository) : super(ChildrenInitial()) {
    // 🔄 Charger les enfants du parent
    on<LoadChildren>((event, emit) async {
      emit(ChildrenLoading());
      try {
        final children = await repository.fetchChildren(
          event.parentId,
          event.token,
        );
        emit(ChildrenLoaded(children));
      } catch (e) {
        emit(ChildrenError(e.toString()));
      }
    });

    // ➕ Ajouter un nouvel enfant
    on<AddChildEvent>((event, emit) async {
      print("🧩 AddChildEvent déclenché");
      emit(ChildrenLoading());

      try {
        // On ne récupère plus de token enfant si on suit la logique simple
        await repository.addChildAndSaveToken(
          event.parentId,
          event.child,
          event.token,
        );

        // Plus besoin de parser ou sauvegarder un token enfant
        // Plus besoin de stocker le childId dans le storage ici

        final children = await repository.fetchChildren(
          event.parentId,
          event.token,
        );
        print("📥 Enfants récupérés : \${children.length}");

        emit(ChildrenLoaded(children));
      } catch (e) {
        print("❌ Erreur lors de l’ajout ou du fetch: \$e");
        emit(ChildrenError(e.toString()));
      }
    });

    // 🗑 Supprimer un enfant
    on<DeleteChildEvent>((event, emit) async {
      try {
        await repository.deleteChildWithPassword(
          // ✅ méthode mise à jour
          childId: event.childId,
          token: event.token,
          password: event.password,
        );

        add(LoadChildren(event.parentId, event.token));
      } catch (e) {
        emit(ChildrenError(e.toString()));
      }
    });
  }
}
