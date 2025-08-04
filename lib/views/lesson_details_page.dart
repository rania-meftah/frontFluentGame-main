import 'package:flutter/material.dart';

class LessonDetailsPage extends StatelessWidget {
  final dynamic lesson;

  const LessonDetailsPage({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final wordResults = lesson.wordResults ?? [];

    return Scaffold(
      appBar: AppBar(title: Text("📝 Lesson Details")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Score: ${lesson.score ?? 0}%",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),
            const Text(
              "📋 Word Results:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),

            // ✅ Display each word with color-coded accuracy
            ...wordResults.map((word) {
              final accuracy = word['accuracy'] ?? 0;

              // ✅ Extract the word text correctly
              final wordText =
                  word['word'] is Map
                      ? word['word']['word'] ?? 'Unknown'
                      : word['word']?.toString() ?? 'Unknown';

              Color color;
              if (accuracy >= 80) {
                color = Colors.green;
              } else if (accuracy >= 50) {
                color = Colors.orange;
              } else {
                color = Colors.red;
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  "• $wordText - ${accuracy.toStringAsFixed(1)}%",
                  style: TextStyle(color: color),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
