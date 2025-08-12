import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/word_model.dart';
import '../models/LessonUnit.dart';

class LessonRepository {
  final _storage = const FlutterSecureStorage();

  // Image par défaut si le backend ne renvoie rien
  static const String _fallbackLessonImage = 'assets/images/cat_next.png';

  // -- Helpers ---------------------------------------------------------------

  String _resolveImage(dynamic raw) {
    final String? img = raw as String?;
    if (img == null || img.isEmpty) return _fallbackLessonImage;
    // Si le backend renvoie un chemin relatif, on préfixe par baseUrl
    if (img.startsWith('http') || img.startsWith('data:')) return img;
    return '$baseUrl$img';
  }

  Map<String, String> _authHeaders(String token) => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  // -- Contenu du cours ------------------------------------------------------

  Future<Map<String, dynamic>> fetchLessonContent({
    required String domainId,
    String? lessonId,
  }) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final query = lessonId != null ? '?lessonId=$lessonId' : '';
    final url = Uri.parse(
      '$baseUrl/api/lessons/domain/$domainId/content$query',
    );

    final res = await http.get(url, headers: _authHeaders(token));
    if (res.statusCode != 200) {
      throw Exception(
        '❌ Erreur fetchLessonContent: ${res.statusCode} => ${res.body}',
      );
    }

    final data = jsonDecode(res.body);
    final wordsJson = (data['words'] as List?) ?? [];
    final words = wordsJson.map((e) => WordModel.fromJson(e)).toList();

    return {'lesson': data['lesson'], 'words': words};
  }

  @Deprecated('Utilise fetchLessonContent() au lieu de lessonNumber')
  Future<List<WordModel>> fetchLessonWords(
    String domainId,
    int lessonNumber, {
    String type = 'word',
  }) async {
    final map = await fetchLessonContent(domainId: domainId);
    return (map['words'] as List<WordModel>);
  }

  // -- Finir un cours --------------------------------------------------------

  Future<Map<String, dynamic>> finishLesson({
    required String domainId,
    required String lessonId,
    required List<WordModel> words,
  }) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final results = words.map((w) => w.toResultJson()).toList();
    final url = Uri.parse('$baseUrl/api/lessons/finish');

    final res = await http.post(
      url,
      headers: _authHeaders(token),
      body: jsonEncode({
        "domain": domainId,
        "lessonId": lessonId,
        "wordResults": results,
        "sentenceResults": [],
      }),
    );

    if (res.statusCode != 201) {
      throw Exception(
        '❌ Erreur finishLesson: ${res.statusCode} => ${res.body}',
      );
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // -- Replay (Play Again) ---------------------------------------------------

  Future<void> resetLessonScore({required String lessonId}) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final url = Uri.parse('$baseUrl/api/lessons/reset-score');
    final res = await http.post(
      url,
      headers: _authHeaders(token),
      body: jsonEncode({"lessonId": lessonId}),
    );

    if (res.statusCode != 200) {
      throw Exception(
        '❌ Erreur resetLessonScore: ${res.statusCode} => ${res.body}',
      );
    }
  }

  // -- Prochaine leçon (utilisée aussi en fallback roadmap) ------------------

  Future<Map<String, dynamic>> getNextLesson(String domainId) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final url = Uri.parse('$baseUrl/api/lessons/next?domainId=$domainId');
    final res = await http.get(url, headers: _authHeaders(token));

    if (res.statusCode != 200) {
      throw Exception(
        '❌ Erreur getNextLesson: ${res.statusCode} => ${res.body}',
      );
    }
    return jsonDecode(res.body) as Map<String, dynamic>; // { next: {...} }
  }

  // -- Roadmap (style Duolingo) ---------------------------------------------

  Future<Map<String, dynamic>> getLessonsRoadmap(String domainId) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final uri = Uri.parse('$baseUrl/api/lessons/roadmap?domainId=$domainId');
    final res = await http.get(uri, headers: _authHeaders(token));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final lessons =
          (data['lessons'] as List? ?? []).map((e) {
              final order = (e['order'] as num?)?.toInt() ?? 0;
              return {
                "id": (e['id'] ?? e['_id']).toString(),
                "order": order,
                "title": (e['title'] as String?) ?? 'Lesson $order',
                "image": _resolveImage(e['image']),
                "isCompleted": e['isCompleted'] == true,
                "isUnlocked": e['isUnlocked'] == true,
              };
            }).toList()
            ..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

      return {"lessons": lessons};
    }

    // Fallback si l’endpoint n’existe pas encore
    if (res.statusCode == 404 || res.statusCode == 501) {
      final next = await getNextLesson(domainId);
      final nx = next['next'];
      if (nx == null || nx['exists'] != true) {
        throw Exception("Aucune leçon disponible pour ce domaine.");
      }
      final nextId = nx['id'] as String;
      return {
        "lessons": [
          {
            "id": nextId,
            "order": 1,
            "title": "Lesson 1",
            "image": _fallbackLessonImage,
            "isCompleted": false,
            "isUnlocked": true,
          },
        ],
      };
    }

    throw Exception('❌ Erreur roadmap: ${res.statusCode} => ${res.body}');
  }

  // Convertir roadmap -> objets UI
  Future<List<LessonUnit>> getLessonsByDomain(String domainId) async {
    final map = await getLessonsRoadmap(domainId);
    final list = (map['lessons'] as List);

    final units =
        list.map((e) {
            final order = (e['order'] as num?)?.toInt() ?? 0;
            return LessonUnit(
              id: (e['id'] ?? e['_id']).toString(), // String (ObjectId)
              title: (e['title'] as String?) ?? 'Lesson $order',
              image: _resolveImage(e['image']),
              isUnlocked: e['isUnlocked'] == true,
              isCompleted: e['isCompleted'] == true,
              order: order,
            );
          }).toList()
          ..sort((a, b) => a.order.compareTo(b.order));

    return units;
  }

  // -- Progress enfant (inchangé) -------------------------------------------

  Future<Map<String, dynamic>> getChildProgress() async {
    final token = await _storage.read(key: 'child_token');
    if (token == null) throw Exception("❌ Token enfant manquant");

    final url = Uri.parse('$baseUrl/api/children/progress');
    final res = await http.get(url, headers: _authHeaders(token));

    if (res.statusCode != 200) {
      throw Exception("Erreur chargement progression : ${res.body}");
    }
    return jsonDecode(res.body);
  }

  Future<void> updateChildProgress({
    required String childId,
    int? score,
    int? progress,
    String? currentLevel,
  }) async {
    final token = await _storage.read(key: 'child_token');

    final res = await http.put(
      Uri.parse('$baseUrl/api/children/$childId/progress'),
      headers: _authHeaders(token ?? ''),
      body: jsonEncode({
        if (score != null) "score": score,
        if (progress != null) "progress": progress,
        if (currentLevel != null) "currentLevel": currentLevel,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception("Erreur mise à jour progression : ${res.body}");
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
    if (token == null) throw Exception("❌ Token enfant manquant");

    final res = await http.put(
      Uri.parse(
        '$baseUrl/api/parents/$parentId/children/$childId/lesson-score',
      ),
      headers: _authHeaders(token),
      body: jsonEncode({
        "languageId": languageId,
        "lessonId": lessonId,
        "newScore": newScore,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception(
        '❌ Erreur update score leçon (${res.statusCode}): ${res.body}',
      );
    }
  }
}
