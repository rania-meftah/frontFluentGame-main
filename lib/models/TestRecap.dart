class TestRecap {
  final int score;
  final String level;
  final String feedback;
  final String language; // ✅ Ajouter cette ligne

  final List<WordResult> wordResults;

  TestRecap({
    required this.score,
    required this.level,
    required this.feedback,
    required this.language, // ✅ Ajouter cette ligne
    required this.wordResults,
  });

  factory TestRecap.fromJson(Map<String, dynamic> json) {
    return TestRecap(
      score: json['score'],
      level: json['level'],
      feedback: json['feedback'],
      language: json['language'] ?? "Unknown", // ✅ Ajout

      wordResults: List<WordResult>.from(
        (json['wordResults'] ?? []).map((w) => WordResult.fromJson(w)),
      ),
    );
  }
}

class WordResult {
  final String word;
  final int accuracy;

  WordResult({required this.word, required this.accuracy});

  factory WordResult.fromJson(Map<String, dynamic> json) {
    return WordResult(word: json['word'], accuracy: json['accuracy']);
  }
}
