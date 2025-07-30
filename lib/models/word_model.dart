class WordModel {
  final String id;
  final String word;
  final String? phonetic;
  final String? wordAudio;
  final List<String>? images;
  final String languageCode;
  final String? domainName;
  final String?
  domainId; // si tu veux aussi utiliser l’ID du domaine (optionnel)

  int accuracy;
  int retryCount;

  WordModel({
    required this.id,
    required this.word,
    this.phonetic,
    this.wordAudio,
    this.images,
    required this.languageCode,
    this.accuracy = 0,
    this.retryCount = 1,
    this.domainName,
    this.domainId,
  });

  factory WordModel.fromJson(Map<String, dynamic> json) {
    return WordModel(
      id: json['_id'] as String,
      word: json['word'] as String,
      phonetic: json['phonetic'] as String?,
      wordAudio: json['wordAudio'] as String?,
      images: List<String>.from(json['images'] ?? []),
languageCode: (json['languageCode'] as String?) ?? '',
      domainName: json['domainName'] as String?,
      domainId:
          json['domain'] is Map
              ? json['domain']['_id'] as String?
              : json['domain'] as String?,
    );
  }

  /// ✅ Cette fonction est utilisée pour envoyer les résultats vers le backend
  Map<String, dynamic> toResultJson() {
    return {
      'word': id, // ObjectId requis par Mongoose
      'text': word, // Le mot prononcé
      'accuracy': accuracy,
      'retryCount': retryCount,
    };
  }
}
