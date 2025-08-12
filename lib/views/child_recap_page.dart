import 'package:flutter/material.dart';
import 'package:my_flutter_app/models/TestRecap.dart';
import 'package:my_flutter_app/models/child_model.dart';
import 'package:my_flutter_app/utils.dart';
import 'package:my_flutter_app/views/LessonsOverviewPage.dart';
import 'package:my_flutter_app/views/TestDetailsPage.dart';
import 'package:my_flutter_app/repositories/test_repository.dart'; // ✅ ajouté

class ChildRecapPage extends StatefulWidget {
  final ChildModel child;

  const ChildRecapPage({super.key, required this.child});

  @override
  State<ChildRecapPage> createState() => _ChildRecapPageState();
}

class _ChildRecapPageState extends State<ChildRecapPage> {
  TestRecap? testRecap;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTestRecap();
  }

  Future<void> _loadTestRecap() async {
    try {
      final recap = await TestRepository().fetchTestRecap(
        widget.child.id!,
      ); // ✅ corriger ici
      setState(() {
        testRecap = recap;
        isLoading = false;
      });
    } catch (e) {
      print("❌ Failed to load test recap: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scoreText = testRecap != null ? "${testRecap!.score}%" : "-";
    final levelText = testRecap?.level ?? "-";

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FF),
      body: SafeArea(
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔙 Back
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.insights, color: Colors.deepPurple),
                          const SizedBox(width: 8),
                          Text(
                            "${widget.child.name}'s Recap",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 👤 Info
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: Colors.grey.shade200,
                              // si avatar dispo -> charge l'image, sinon null
                              foregroundImage:
                                  (widget.child.avatar != null &&
                                          widget.child.avatar!.isNotEmpty)
                                      ? NetworkImage(
                                        fixUrl(widget.child.avatar!),
                                      ) // ou FileImage/AssetImage selon ton cas
                                      : null,

                              child:
                                  widget.child.avatar == null
                                      ? const Icon(Icons.person, size: 36)
                                      : null,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${widget.child.name} - ${widget.child.age} years old",
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 🧪 Test Result
                      GestureDetector(
                        onTap: () {
                          if (testRecap != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => TestDetailsPage(
                                      recap: testRecap!,
                                    ), // ✅ corriger ici
                              ),
                            );
                          }
                        },
                        child: _buildSectionCard(
                          title: "🧪 Test Result",
                          preview: "Score: $scoreText, Level: $levelText",
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 📚 Completed Lessons
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      LessonsOverviewPage(child: widget.child),
                            ),
                          );
                        },
                        child: _buildSectionCard(
                          title: "📚 Completed Lessons",
                          preview:
                              "${widget.child.completedLessons.length} lesson(s) completed",
                        ),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required String preview}) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const Divider(height: 20),
            Text(preview),
            const SizedBox(height: 8),
            const Text("👉 View details", style: TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }
}
