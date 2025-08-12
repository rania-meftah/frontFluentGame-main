import 'dart:convert';
import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:my_flutter_app/constants.dart';
import '../models/AnswerReview.model.dart';

class ReviewRepository {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<AnswerReview>> fetchReviews({required String lessonId}) async {
    final token = await _storage.read(key: 'child_token');
    if (token == null || token.isEmpty) {
      throw Exception("❌ Token enfant manquant");
    }

    // ابنِ الـ URI بالـ queryParameters باش تضمن الترميز الصحيح
    final uri = Uri.parse('$baseUrl/api/lessons/review')
        .replace(queryParameters: {'lessonId': lessonId});

    http.Response response;
    try {
      response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw Exception('❌ Délai dépassé. Vérifiez votre connexion.');
    } catch (e) {
      throw Exception('❌ Erreur réseau: $e');
    }

    if (response.statusCode == 401) {
      throw Exception('🔒 Session expirée. Veuillez vous reconnecter.');
    }
    if (response.statusCode != 200) {
      throw Exception('❌ Erreur serveur ${response.statusCode}');
    }

    final body = jsonDecode(response.body);

    // بعض الـ backends يرجّعوا 'wordResults'
    // و البعض الآخر يقسّمهم 'firstTry' و 'retried'
    final List items = [];
    if (body is Map<String, dynamic>) {
      if (body['wordResults'] is List) {
        items.addAll(body['wordResults'] as List);
      } else {
        if (body['firstTry'] is List) items.addAll(body['firstTry'] as List);
        if (body['retried']  is List) items.addAll(body['retried']  as List);
      }
    }

    return items.map((e) => AnswerReview.fromJson(e as Map<String, dynamic>)).toList();
  }
}
