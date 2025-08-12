class WordModel {
  final String id;
  final String word;
  final String? phonetic;
  final String? wordAudio;
  final List<String>? images;
  final String languageCode;
  final String? domainName;
  final String? domainId;

  int accuracy;
  int retryCount; // كم مرّة جرّب هذه الكلمة خلال هذه الجلسة

  WordModel({
    required this.id,
    required this.word,
    this.phonetic,
    this.wordAudio,
    this.images,
    required this.languageCode,
    this.accuracy = 0,
    this.retryCount = 0, // ⬅️ أول ما يبدأ الدرس يكون 0، وأول محاولة ترفعه لـ 1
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

  /// Payload بسيط لو حبّيت تبعث النتائج للباك
  Map<String, dynamic> toResultJson() {
    return {
      'word': id, // ObjectId
      'text': word, // لمجرّد المعلومة
      'accuracy': accuracy,
      'retryCount': retryCount,
    };
  }
}
