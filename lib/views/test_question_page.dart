// lib/views/test_question_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/test_repository.dart';
import '../blocs/test/test_bloc.dart';
import '../blocs/test/test_event.dart';
import '../blocs/test/test_state.dart';
import 'result_page.dart';
import 'pronunciation_page.dart';

class TestQuestionPage extends StatelessWidget {
  const TestQuestionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TestBloc(TestRepository())..add(LoadTestWords()),
      child: BlocBuilder<TestBloc, TestState>(
        builder: (context, state) {
          if (state is TestLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is TestFinished) {
            // → Récupère la langue depuis le premier mot (fallback "en")
            final testLoadedState = context.read<TestBloc>().state;
            String langueCode = "en"; // valeur par défaut

            if (testLoadedState is TestLoaded &&
                testLoadedState.words.isNotEmpty) {
              langueCode = testLoadedState.words.first.languageCode;
            }

            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Test Completed",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Image.asset("assets/images/test.png", height: 200),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: () {
                          context.read<TestBloc>().add(
                            FinishTest(state.wordResults, langueCode),
                          );
                        },
                        child: const Text(
                          "See My Results",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (state is TestResultState) {
            Future.microtask(() {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => ResultPage(
                        score: state.score,
                        feedback: state.feedback,
                        level: state.level, // passe le level aussi
                      ),
                ),
              );
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is TestError) {
            return Scaffold(
              body: Center(child: Text("❌ Erreur : ${state.message}")),
            );
          }

          if (state is TestLoaded) {
            if (state.words.isEmpty) {
              return const Scaffold(
                body: Center(child: Text("Aucun mot trouvé pour ce test.")),
              );
            }

            // ✅ mots disponibles → tu peux aller à PronunciationPage
            return PronunciationPage(
              words: state.words,
            ); // 👈 (si tu passes les mots)
          }

          // fallback en cas de state non reconnu
          return const Scaffold(
            body: Center(child: Text("État de test inconnu.")),
          );
        },
      ),
    );
  }
}
