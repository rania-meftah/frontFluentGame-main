class AnswerReview {
  final String word;
  final bool isCorrect;
  final double accuracy;
  final int retryCount;
  final List<String> phonemeErrors; // 🆕

  AnswerReview({
    required this.word,
    required this.isCorrect,
    required this.accuracy,
    required this.retryCount,
    required this.phonemeErrors,
  });

  factory AnswerReview.fromJson(Map<String, dynamic> json) {
    return AnswerReview(
      word: json['word'] ?? '',
      isCorrect: json['isCorrect'] ?? false,
      accuracy: (json['accuracy'] ?? 0).toDouble(),
      retryCount: json['retryCount'] ?? 0,
      phonemeErrors: List<String>.from(json['phonemeErrors'] ?? []), // 🆕
    );
  }
}
