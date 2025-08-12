import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_flutter_app/blocs/lesson/lesson_bloc.dart';
import 'package:my_flutter_app/repositories/lesson_repository.dart';
import 'package:my_flutter_app/views/LessonPronunciationPage.dart';
import 'package:my_flutter_app/views/ReviewScreen.dart';
import 'package:my_flutter_app/views/leaderboard_page.dart';
import 'package:my_flutter_app/views/lesson_progress_page.dart';
import 'package:my_flutter_app/views/HomeChildPage.dart';

class LessonStatsPage extends StatelessWidget {
  final int score;
  final int totalWords;
  final int correctWords;
  final int wrongWords;
  final List<Map<String, dynamic>> results;

  // IDs فقط
  final String domainId; // نطاق الدومين
  final String lessonId; // Mongo _id (String)
  final String level; // easy / medium / hard

  // اختياري لو لازلت تستعمله في UI آخر
  final int? lessonNumber;

  const LessonStatsPage({
    super.key,
    required this.score,
    required this.totalWords,
    required this.correctWords,
    required this.wrongWords,
    required this.results,
    required this.domainId,
    required this.lessonId,
    required this.level,
    this.lessonNumber,
  });

  @override
  Widget build(BuildContext context) {
    // إحصائيات مشتقة
    final int directCorrect =
        results
            .where(
              (r) => (r['accuracy'] ?? 0) >= 80 && (r['retryCount'] ?? 1) == 1,
            )
            .length;
    final int retried = results.where((r) => (r['retryCount'] ?? 1) > 1).length;

    // لو LessonProgressPage يتطلب int:
    final int currentLessonIdValue =
        int.tryParse(lessonId) ?? (lessonNumber ?? 0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Column(
              children: [
                Image.asset("assets/images/statistiques.png", height: 140),
                const SizedBox(height: 10),
                const Text(
                  "Your Score",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "$score pts",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // بطاقة الإحصائيات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _statRow("🧠 Total Questions", totalWords),
                    _statRow("✅ Correct (1st try)", directCorrect),
                    _statRow("🔁 Retried", retried),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // أزرار الأكشن
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 16,
                children: [
                  // Play Again
                  _imageActionButton(
                    assetImage: "assets/images/play.png",
                    label: "Play Again",
                    onTap: () async {
                      try {
                        // 1) Reset score في الباك
                        await LessonRepository().resetLessonScore(
                          lessonId: lessonId,
                        );

                        // 2) ارجع لنفس الدرس بنفس الـ lessonId
                        //    الصفحة تشحن المحتوى وحدها على init
                        //    (ما يلزمش نبعت Event إضافي)
                        // ignore: use_build_context_synchronously
                        await Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => BlocProvider(
                                  create: (_) => LessonBloc(LessonRepository()),
                                  child: LessonPronunciationPage(
                                    domainId: domainId,
                                    lessonId: lessonId,
                                    level: level,
                                  ),
                                ),
                          ),
                        );
                      } catch (e) {
                        // ignore: use_build_context_synchronously
                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: const Text("Erreur"),
                                content: Text(
                                  "Échec lors du reset du score :\n$e",
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text("OK"),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                        );
                      }
                    },
                  ),

                  // Review
                  _imageActionButton(
                    assetImage: "assets/images/review.png",
                    label: "Review",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => ReviewScreen(lessonId: lessonId),
                        ),
                      );
                    },
                  ),

                  // Leaderboard
                  _imageActionButton(
                    assetImage: "assets/images/leaderboard.png",
                    label: "Leaderboard",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  const LeaderboardPage(initialPeriod: 'today'),
                        ),
                      );
                    },
                  ),

                  // Home
                  // Home
                  _imageActionButton(
                    assetImage: "assets/images/home.png",
                    label: "Home",
                    onTap: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const HomeChildPage(),
                        ),
                        (route) => false, // vide toute la pile
                      );
                    },
                  ),

                  // Next Lesson (لو لازلت تعتمد على ProgressPage)
                  _imageActionButton(
                    assetImage: "assets/images/next.png",
                    label: "Next Lesson",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => LessonProgressPage(
                                currentLessonId: currentLessonIdValue,
                                currentLessonNumber: lessonNumber ?? 0,
                                domainId: domainId,
                                level: level,
                              ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            "$value",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _imageActionButton({
    required String assetImage,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.purple.shade50,
            ),
            padding: const EdgeInsets.all(8),
            child: Image.asset(assetImage, fit: BoxFit.contain),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
