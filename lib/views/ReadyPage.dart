import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../blocs/lesson/lesson_bloc.dart';
import '../repositories/lesson_repository.dart';
import 'LessonPronunciationPage.dart';

class ReadyPage extends StatefulWidget {
  final String domainId;
  final String level;
  final String lessonType; // 'pronunciation' or 'paragraph'

  const ReadyPage({
    super.key,
    required this.domainId,
    required this.level,
    required this.lessonType,
  });

  @override
  State<ReadyPage> createState() => _ReadyPageState();
}

class _ReadyPageState extends State<ReadyPage> {
  bool _loading = false;

  Future<void> _goToLesson() async {
    if (_loading) return;
    setState(() => _loading = true);

    const storage = FlutterSecureStorage();
    final safeKey = 'domain_visited_${Uri.encodeComponent(widget.domainId)}';

    try {
      // علّم الدومين كمزارة (أول مرة)
      await storage.write(key: safeKey, value: 'true');

      if (!mounted) return;

      // ✅ من غير منجيب "next" من السيرفر: خلّي lessonId = null
      // والباك يرجّعلنا الدرس التالي حسب الـ roadmap
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => LessonBloc(LessonRepository()),
                child: LessonPronunciationPage(
                  domainId: widget.domainId,
                  lessonId: null, // 👈 أهم تغيير
                  level: widget.level,
                ),
              ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible de démarrer la leçon.")),
      );
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imagePath =
        widget.lessonType == 'pronunciation'
            ? 'assets/images/clapperboard.png'
            : 'assets/images/microphone.png';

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
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _goToLesson,
                  icon:
                      _loading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.rocket_launch),
                  label: Text(_loading ? "Loading..." : "Let's Go!"),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
