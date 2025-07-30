import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/language_model.dart';
import '../constants.dart';

class LanguageService {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  // 🔁 1. Récupérer toutes les langues disponibles
  Future<List<LanguageModel>> fetchLanguages() async {
    try {
      final token = await storage.read(key: 'child_token');
      if (token == null) throw Exception("Token manquant !");

      final response = await http.get(
        Uri.parse('$baseUrl/api/languages/all'),
        headers: {'Authorization': 'Bearer $token'},
      );

      print("✅ Status: ${response.statusCode}");
      print("✅ Body: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => LanguageModel.fromJson(json)).toList();
      } else {
        throw Exception(
          'Erreur backend: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des langues: $e');
      rethrow;
    }
  }

  // 🔁 2. Sélectionner une langue pour l’enfant ou via le parent
  Future<void> selectLanguage(String languageId, String? childId) async {
    try {
      final token = await storage.read(key: 'child_token');
      if (token == null) throw Exception("❌ Token enfant manquant !");

      // 🧠 Décoder le token pour récupérer le type (child / parent)
      final parts = token.split('.');
      if (parts.length != 3) throw Exception("❌ Token invalide !");
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payloadMap = json.decode(payload);
      final type = payloadMap['type'];

      // 🔄 Construction du corps conditionnel
      final Map<String, dynamic> body = {
        'languageId': languageId,
        if (type == 'parent')
          'childId': childId, // ✅ Ajouter seulement si parent
      };

      final response = await http.post(
        Uri.parse('$baseUrl/api/languages/select'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      print("✅ SelectLanguage Status: ${response.statusCode}");
      print("✅ SelectLanguage Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception('❌ Erreur : ${response.body}');
      }

      final data = json.decode(response.body);
      final childToken = data['token'];

      if (childToken != null) {
        await storage.write(key: 'chiltoken', value: childToken);
        print("✅ Nouveau token enfant stocké avec succès !");

        // 🧾 Debug payload du nouveau token
        try {
          final newParts = childToken.split('.');
          if (newParts.length == 3) {
            final newPayload = utf8.decode(
              base64Url.decode(base64Url.normalize(newParts[1])),
            );
            final newPayloadMap = json.decode(newPayload);
            print("🧠 Nouveau payload : $newPayloadMap");
          }
        } catch (e) {
          print("⚠️ Erreur lors du décodage du nouveau token : $e");
        }
      } else {
        print("⚠️ Aucun token enfant retourné !");
      }
    } catch (e) {
      print('❌ Erreur lors de la sélection de la langue: $e');
      rethrow;
    }
  }
}
