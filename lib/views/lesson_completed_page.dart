import 'package:flutter/material.dart';
import 'lesson_stats_page.dart';

class LessonCompletedPage extends StatelessWidget {
  final int score;
  final int totalWords;
  final int correctWords;
  final int wrongWords;
  final List<Map<String, dynamic>> results;

  // ❗️نستعمل IDs فقط
  final String domainId;
  final String lessonId;
  final String level;

  // اختياري لو لازلت تستعمله في شاشة قديمة
  final int? lessonNumber;

  const LessonCompletedPage({
    super.key,
    required this.score,
    required this.totalWords,
    required this.correctWords,
    required this.wrongWords,
    required this.results,
    required this.domainId,
    required this.lessonId,
    required this.level,
    this.lessonNumber, // optional
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/finishlesson.png', height: 220),
                const SizedBox(height: 20),
                const Text(
                  "Lesson Completed 🎉",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.pinkAccent,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Great job! You’ve successfully finished this lesson 💪",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => LessonStatsPage(
                              score: score,
                              totalWords: totalWords,
                              correctWords: correctWords,
                              wrongWords: wrongWords,
                              results: results,
                              // ❗️خليها domainId فقط
                              domainId: domainId,
                              lessonId: lessonId,
                              level: level,
                              // لو لازلت تحتاج رقم الدرس:
                              lessonNumber: lessonNumber ?? 0,
                            ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  icon: const Icon(Icons.bar_chart),
                  label: const Text("View My Results"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
