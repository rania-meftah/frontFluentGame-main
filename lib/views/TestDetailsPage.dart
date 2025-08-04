import 'package:flutter/material.dart';
import 'package:my_flutter_app/models/TestRecap.dart';

class TestDetailsPage extends StatelessWidget {
  final TestRecap recap;

  const TestDetailsPage({super.key, required this.recap});

  Color getAccuracyColor(int accuracy) {
    if (accuracy >= 80) return Colors.green;
    if (accuracy >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final sortedResults = List<WordResult>.from(recap.wordResults)
      ..sort((a, b) => a.accuracy.compareTo(b.accuracy));

    return Scaffold(
      appBar: AppBar(title: const Text("🧪 Test Summary")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "• Global Score: ${recap.score}%",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text("💬 Feedback: ${recap.feedback}"),
            const SizedBox(height: 16),

            const Text(
              "📝 Word Performance:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (sortedResults.isEmpty)
              const Text("No words were tested.")
            else
              Expanded(
                child: ListView.builder(
                  itemCount: sortedResults.length,
                  itemBuilder: (context, index) {
                    final result = sortedResults[index];
                    final color = getAccuracyColor(result.accuracy);

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: Text("${index + 1}"),
                        title: Text(result.word),
                        trailing: Text(
                          "${result.accuracy}%",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
