import 'package:flutter_bloc/flutter_bloc.dart';
import 'language_event.dart';
import 'language_state.dart';
import '../../services/language_service.dart';

class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  final LanguageService service;

  LanguageBloc({required this.service}) : super(LanguageInitial()) {
    // 🔁 Chargement des langues
    on<LoadLanguagesEvent>((event, emit) async {
      emit(LanguageLoading());
      try {
        final languages = await service.fetchLanguages();
        emit(LanguageLoaded(languages));
      } catch (e) {
        emit(LanguageError("Erreur lors du chargement des langues : $e"));
      }
    });

    // 🔁 Sélection de langue (avec childId optionnel)
    on<SelectLanguageEvent>((event, emit) async {
      try {
        await service.selectLanguage(event.languageId, event.childId);
        emit(LanguageSelected());
      } catch (e) {
        emit(LanguageError("Erreur lors de la sélection : $e"));
      }
    });
  }
}
