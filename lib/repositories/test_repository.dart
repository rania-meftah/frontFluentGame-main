import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_flutter_app/models/TestRecap.dart';
import 'package:my_flutter_app/models/child_model.dart';
import '../models/word_model.dart';
import '../constants.dart';

class TestRepository {
  final storage = FlutterSecureStorage();

  // 🧠 Charger les mots du test (enfant)
  Future<List<WordModel>> fetchTestWords() async {
    final token = await storage.read(key: 'child_token');
    if (token == null) {
      throw Exception("❌ Token enfant manquant !");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/api/tests/test-words"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        if (data.isEmpty) {
          print("⚠️ Aucun mot reçu pour le test.");
          return []; // évite crash + permet d'afficher un message côté UI
        }

        return data.map<WordModel>((w) => WordModel.fromJson(w)).toList();
      } else {
        throw Exception("❌ Réponse inattendue du serveur : pas une liste.");
      }
    } else {
      throw Exception(
        "❌ Erreur de chargement des mots : ${response.statusCode}\n${response.body}",
      );
    }
  }

  // ✅ Enregistrer le test (enfant)
  Future<Map<String, dynamic>> finishTest(
    List<Map<String, dynamic>> wordResults,
  ) async {
    final token = await storage.read(key: 'child_token');
    if (token == null) {
      throw Exception("❌ Token enfant manquant !");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/api/tests/finish"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'wordResults': wordResults}),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      print("✅ Résultat Test: $data");
      return {
        'testId': data['testId'],
        'score': data['score'],
        'level': data['level'],
        'feedback': data['feedback'],
      };
    } else {
      throw Exception("❌ Erreur lors de l'enregistrement du test");
    }
  }

  // ✅ Récupérer le récapitulatif de test pour un enfant (parent)
  Future<TestRecap> fetchTestRecap(String childId, {String? languageId}) async {
    final token = await storage.read(key: 'parent_token');
    if (token == null) throw Exception("❌ Parent token missing!");

    try {
      final uri = Uri.parse(
        "$baseUrl/api/tests/recap/$childId${languageId != null ? '?language=$languageId' : ''}",
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("📥 Test recap received: $data");

        return TestRecap.fromJson(data);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(
          "❌ Error loading test recap: ${error['message'] ?? response.body}",
        );
      }
    } catch (e) {
      print("🚨 Exception in fetchTestRecap: $e");
      throw Exception("❌ Network/server error: $e");
    }
  }
}
