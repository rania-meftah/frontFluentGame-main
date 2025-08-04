import 'package:flutter/material.dart';
import 'package:my_flutter_app/models/child_model.dart';
import 'lesson_details_page.dart';

class LessonsOverviewPage extends StatelessWidget {
  final ChildModel child;

  const LessonsOverviewPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("📚 Leçons complétées")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: child.completedLessons.length,
        itemBuilder: (context, index) {
          final lesson = child.completedLessons[index];
          return Card(
            child: ListTile(
              title: Text("Leçon ${index + 1}"), // ✅ plus d'ID brut ici
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonDetailsPage(lesson: lesson),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
