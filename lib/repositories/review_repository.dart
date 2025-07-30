import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:my_flutter_app/constants.dart';
import '../models/AnswerReview.model.dart';

class ReviewRepository {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<AnswerReview>> fetchReviews({required String lessonId}) async {
    final token = await _storage.read(key: 'child_token');
    print("🧪 TOKEN LU dans fetchReviews: $token");

    if (token == null) throw Exception("❌ Token enfant manquant");

    // Optionnel : Debug JWT
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final payload = utf8.decode(
          base64Url.decode(base64Url.normalize(parts[1])),
        );
        final payloadMap = json.decode(payload);
        print("🧾 Payload JWT (fetchReviews): $payloadMap");

        if (!payloadMap.containsKey('childId')) {
          print("❌ Attention: 'childId' manquant dans le token.");
        }
      }
    } catch (e) {
      print("❌ Erreur décodage token dans fetchReviews: $e");
    }

    final url = '$baseUrl/api/lesson/review?lessonId=$lessonId';
    print("📤 URL GET: $url");

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('📥 Status code: ${response.statusCode}');
    print('📥 Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List wordResults = data['wordResults'] ?? [];
      return wordResults
          .map((e) => AnswerReview.fromJson(e))
          .toList(); // ✅ ligne complétée
    } else {
      throw Exception('❌ Erreur serveur ${response.statusCode}');
    }
  }
}
