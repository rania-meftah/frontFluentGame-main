import 'package:my_flutter_app/constants.dart';

String fixUrl(String relativePath) {
  if (relativePath.contains('audio/fr/mots')) {
    return '$baseUrl/audio_fr/words/${relativePath.split('/').last}';
  }

  if (relativePath.contains('audio/fr/phrases')) {
    return '$baseUrl/audio_fr/sentences/${relativePath.split('/').last}';
  }

  if (relativePath.contains('audio/en/mots')) {
    return '$baseUrl/audio_en/words/${relativePath.split('/').last}';
  }

  if (relativePath.contains('audio/en/phrases')) {
    return '$baseUrl/audio_en/sentences/${relativePath.split('/').last}';
  }

  // fallback classique
  return baseUrl +
      (relativePath.startsWith('/') ? relativePath : '/$relativePath');
}
