import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/word_model.dart';

class LessonRepository {
  final _storage = const FlutterSecureStorage();
  Future<List<WordModel>> fetchLessonWords(
    String domainId,
    int lessonNumber, {
    String type = 'word',
  }) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final url = '$baseUrl/api/lesson/domain/$domainId/$lessonNumber?type=$type';
    print("📤 Requête GET vers: $url");

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print("📥 Status HTTP: ${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['words'] == null || data['words'] is! List) {
        throw Exception("❌ Mauvais format de réponse");
      }

      return (data['words'] as List).map((e) => WordModel.fromJson(e)).toList();
    } else {
      throw Exception("❌ Leçon introuvable (status ${response.statusCode})");
    }
  }

  Future<Map<String, dynamic>> finishLesson(
    List<WordModel> words,
    String domainId,
    int lessonNumber,
  ) async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: 'child_token');

    if (token == null) throw Exception("❌ Token enfant manquant");

    print("✅ TOKEN ENFANT ACTUEL: $token");

    // 🔍 Extraction du childId depuis le JWT
    String? childId;
    try {
      final parts = token.split('.');
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payloadMap = json.decode(payload);
      childId = payloadMap['childId'];

      if (childId == null) {
        throw Exception("❌ Token invalide : childId manquant");
      }
      print("📤 childId extrait : $childId");
    } catch (e) {
      print("❌ Erreur décodage JWT: $e");
      throw Exception("❌ Erreur de décodage du token");
    }

    // ✅ Construction du body
    final results = words.map((w) => w.toResultJson()).toList();
    final url = Uri.parse('$baseUrl/api/lesson/finish');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final body = {
      "domain": domainId,
      "lessonNumber": lessonNumber,
      "wordResults": results,
      "sentenceResults": [],
    };

    print("📤 Envoi POST vers /lesson/finish avec body : ${jsonEncode(body)}");

    final client = http.Client();

    try {
      final response = await client.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
      print('📥 Status code: ${response.statusCode}');
      print('📥 Body: ${response.body}');

      if (response.statusCode == 201) {
        final finishData = jsonDecode(response.body);
        final lessonId = finishData['lesson']?['id']; // ✅ ✅ correction ici

        if (lessonId == null) {
          throw Exception("❌ lessonId manquant dans la réponse");
        }

        print("✅ lessonId récupéré : $lessonId");

        // 🔄 Requête GET review
        final reviewUrl = Uri.parse(
          '$baseUrl/api/lesson/review?lessonId=$lessonId',
        );
        final reviewResponse = await client.get(reviewUrl, headers: headers);

        print('📥 [REVIEW] Status code: ${reviewResponse.statusCode}');
        print('📥 [REVIEW] Body: ${reviewResponse.body}');

        if (reviewResponse.statusCode == 200) {
          final reviewData = jsonDecode(reviewResponse.body);
          return {
            "lesson": finishData['lesson'], // ✅ renvoie tout l'objet lesson
            "score": finishData['score'] ?? 0, // ✅ renvoie le score
            "review": reviewData, // ✅ renvoie la review
          };
        } else {
          throw Exception(
            "❌ Erreur lors du chargement de la review : ${reviewResponse.body}",
          );
        }
      } else {
        throw Exception('❌ Erreur ${response.statusCode}: ${response.body}');
      }
    } finally {
      client.close();
    }
  }

  Future<void> resetLessonScore(String lessonId) async {
    final token = await _storage.read(key: 'child_token');

    if (token == null) {
      throw Exception("❌ Token enfant manquant");
    }

    // 🔍 Extraire le childId depuis le token JWT
    String? childId;
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception("❌ Format du token JWT invalide");
      }

      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payloadMap = json.decode(payload);

      childId = payloadMap['childId'];

      if (childId == null || childId.toString().isEmpty) {
        throw Exception("❌ Token invalide : champ childId manquant");
      }
    } catch (e) {
      print("❌ Erreur décodage JWT pour reset : $e");
      throw Exception("❌ Erreur de décodage du token JWT");
    }

    final url = Uri.parse('$baseUrl/api/children/reset-lesson-score');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "lessonId": lessonId, // ✅ nouvelle clé attendue par le backend
      "childId": childId,
    });

    print("📤 Envoi POST /reset-lesson-score : $body");

    final response = await http.post(url, headers: headers, body: body);

    print('📥 Status code (reset): ${response.statusCode}');
    print('📥 Body (reset): ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        '❌ Erreur lors du reset (${response.statusCode}): ${response.body}',
      );
    }

    print("✅ Réinitialisation du score réussie !");
  }

  Future<void> updateChildProgress({
    required String childId,
    int? score,
    int? progress,
    String? currentLevel,
  }) async {
    final token = await _storage.read(key: 'child_token');

    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final url = Uri.parse('$baseUrl/api/children/$childId/progress');

    final body = jsonEncode({
      if (score != null) "score": score,
      if (progress != null) "progress": progress,
      if (currentLevel != null) "currentLevel": currentLevel,
    });

    final response = await http.put(url, headers: headers, body: body);

    if (response.statusCode != 200) {
      throw Exception("Erreur mise à jour progression : ${response.body}");
    }

    print("✅ Progression mise à jour avec succès !");
  }

  Future<Map<String, dynamic>> getChildProgress() async {
    final token = await _storage.read(key: 'child_token');

    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final url = Uri.parse('$baseUrl/api/children/progress'); // 🔍 GET route

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("✅ Progression récupérée : $data");
      return data;
    } else {
      throw Exception("Erreur chargement progression : ${response.body}");
    }
  }

  Future<void> updateLessonScore({
    required String parentId,
    required String childId,
    required String languageId,
    required String lessonId,
    required int newScore,
  }) async {
    final token = await _storage.read(key: 'child_token');

    if (token == null) {
      throw Exception("❌ Token enfant manquant");
    }

    final url = Uri.parse(
      '$baseUrl/api/parents/$parentId/children/$childId/lesson-score',
    );

    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      "languageId": languageId,
      "lessonId": lessonId,
      "newScore": newScore,
    });

    print("📤 PUT /lesson-score => $body");

    final response = await http.put(url, headers: headers, body: body);

    print("📥 Response (${response.statusCode}): ${response.body}");

    if (response.statusCode != 200) {
      throw Exception(
        '❌ Erreur update score leçon (${response.statusCode}): ${response.body}',
      );
    }

    print("✅ Score leçon mis à jour avec succès !");
  }
}
