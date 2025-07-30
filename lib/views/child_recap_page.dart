import 'package:flutter/material.dart';
import 'package:my_flutter_app/models/child_model.dart';
import 'package:my_flutter_app/repositories/test_repository.dart';

class ChildRecapPage extends StatelessWidget {
  final ChildModel child;

  const ChildRecapPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FF),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: TestRepository().fetchTestRecap(child.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Text("❌ ${snapshot.error ?? 'Erreur inconnue'}"),
              );
            }

            final data = snapshot.data!;
            final score = data['score'] ?? 0;
            final level = data['level'] ?? "Niveau inconnu";
            final feedback = data['feedback'] ?? "Aucun feedback disponible";
            final language = data['language'] ?? "Langue inconnue";
            final wordResults = List<Map<String, dynamic>>.from(
              data['wordResults'] ?? [],
            );
            wordResults.sort((a, b) => a['accuracy'].compareTo(b['accuracy']));
            final worstWords = wordResults.take(3).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔙 Retour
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
                        "Récapitulatif de ${child.name}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 👶 Enfant
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: child.avatar != null
                              ? AssetImage("assets/avatars/${child.avatar!}")
                              : null,
                          child: child.avatar == null
                              ? const Icon(Icons.person, size: 36)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text("${child.name} - ${child.age} ans"),
                        Text("Langue : $language"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 📊 Résumé test
                  _buildSectionCard(
                    title: "🧪 Résultat du test",
                    children: [
                      Text("• Niveau : $level"),
                      Text("• Score : $score%"),
                      const SizedBox(height: 8),
                      const Text("💬 Feedback :", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(feedback),
                      const SizedBox(height: 12),
                      const Text("⚠️ Mots les plus difficiles :", style: TextStyle(fontWeight: FontWeight.bold)),
                      if (worstWords.isEmpty)
                        const Text("✅ Aucun mot difficile détecté."),
                      ...worstWords.map((w) => Text("• ${w['word']} (${w['accuracy']}%)")),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 📚 Leçons (placeholder)
                  _buildSectionCard(
                    title: "📚 Leçons récentes",
                    children: const [
                      Text("🔜 À venir : affichage des scores et progrès par leçon."),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}
