import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/lesson/lesson_bloc.dart';
import '../blocs/lesson/lesson_event.dart';
import '../repositories/lesson_repository.dart';
import 'LessonPronunciationPage.dart';

class ReadyPage extends StatelessWidget {
  final String domainId;
  final String level;
  final String lessonType; // 'pronunciation' or 'paragraph'

  const ReadyPage({
    super.key,
    required this.domainId,
    required this.level,
    required this.lessonType,
  });

  Future<void> _goToLesson(BuildContext context) async {
    const storage = FlutterSecureStorage();

    // ✅ ENCODER LA CLÉ POUR SÉCURITÉ
    final safeKey = 'domain_visited_${Uri.encodeComponent(domainId)}';

    await storage.write(key: safeKey, value: 'true');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => LessonBloc(LessonRepository()),
              child: LessonPronunciationPage(
                domainId: domainId,
                lessonNumber: 1,
                level: level,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String imagePath;

    if (lessonType == 'pronunciation') {
      imagePath = 'assets/images/clapperboard.png';
    } else {
      imagePath = 'assets/images/microphone.png';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7F0),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(imagePath, height: 180),
              const SizedBox(height: 30),
              const Text(
                "Are you ready to start your first lesson?",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () => _goToLesson(context),
                icon: const Icon(Icons.rocket_launch),
                label: const Text("Let's Go!"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF09935),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
