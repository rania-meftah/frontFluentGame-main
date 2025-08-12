import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/child_model.dart';
import '../constants.dart';

class ChildrenRepository {
  // 🔍 Récupérer la liste des enfants
  Future<List<ChildModel>> fetchChildren(String parentId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/children'), // ✅ route corrigée
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data is Map && data.containsKey('children')) {
        final children = data['children'];
        if (children is List) {
          return children.map((e) => ChildModel.fromJson(e)).toList();
        }
      }

      return [];
    } else {
      throw Exception(
        'Erreur lors du chargement des enfants (${response.statusCode})',
      );
    }
  }

  final FlutterSecureStorage storage = FlutterSecureStorage();

  // ✅ Ajouter un enfant
  Future<void> addChildAndSaveToken(
    String parentId,
    ChildModel child,
    String parentToken,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/children/add-child'),
      headers: {
        'Authorization': 'Bearer $parentToken',
        'Content-Type': 'application/json',
      },
      body: json.encode(child.toJson()),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = json.decode(response.body);

      final childToken = data['token'];
      final childId =
          data['child']?['_id']; // ⚠️ s'assurer du bon nom ici (ex: 'childId')

      if (childToken == null || childId == null) {
        throw Exception("❌ Token ou ID enfant manquant dans la réponse.");
      }

      final storage = const FlutterSecureStorage();

      // ✅ 1. Sauvegarde token unique de l’enfant
      await storage.write(key: 'child_token_$childId', value: childToken);

      // ✅ 2. Enregistre le token actif et l'ID de l'enfant actif
      await storage.write(key: 'child_token', value: childToken);
      await storage.write(key: 'active_child_id', value: childId);

      print("✅ Token pour enfant $childId enregistré et activé avec succès !");
    } else {
      final data = json.decode(response.body);
      throw Exception(
        data['message'] ?? "❌ Erreur lors de l'ajout de l’enfant",
      );
    }
  }

  Future<void> deleteChildWithPassword({
    required String childId,
    required String password,
    required String token,
  }) async {
    final url = Uri.parse('$baseUrl/api/children/$childId');

    final request =
        http.Request("DELETE", url)
          ..headers.addAll({
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          })
          ..body = jsonEncode({'password': password});

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode != 200) {
        final decoded = jsonDecode(responseBody);
        final errorMessage = decoded['message'] ?? 'Erreur inconnue';
        throw Exception('Erreur ${response.statusCode} : $errorMessage');
      }

      print("✅ Enfant supprimé avec succès.");
    } catch (e) {
      print("❌ Erreur lors de la suppression : $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchActiveChildProfile() async {
    final token = await storage.read(key: 'child_token');
    if (token == null) {
      throw Exception("Token enfant non trouvé");
    }

    final response = await http.get(
      Uri.parse(
        '$baseUrl/api/children/me',
      ), // endpoint que tu dois avoir dans ton backend
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Erreur API (${response.statusCode}): ${response.body}");
    }
  }

  Future<void> selectDomainForChild(String domainId, String languageId) async {
    final token = await storage.read(key: 'child_token');

    if (token == null) {
      throw Exception("❌ Token enfant manquant");
    }

    // 🔍 Décodage JWT pour extraire le childId
    final parts = token.split('.');
    if (parts.length != 3) throw Exception("❌ Format de token invalide");

    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final Map<String, dynamic> payloadMap = json.decode(payload);
    final childId = payloadMap['childId'];

    if (childId == null) {
      throw Exception("❌ childId introuvable dans le token");
    }

    final url = Uri.parse('$baseUrl/api/children/$childId/select-domain');
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({"domainId": domainId, "languageId": languageId});

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        "❌ Erreur backend selectDomainForChild: ${response.body}",
      );
    }

    print("✅ Domaine sélectionné avec succès");
  }

  Future<String?> childLogin({
    required String childId,
    // Ajoute d'autres paramètres si besoin (ex: password)
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/children/login'), // adapte l'URL à ton backend
      headers: {
        'Content-Type': 'application/json',
        "Authorization": 'Bearer ${await storage.read(key: 'parent_token')}',
      },

      body: json.encode({'childId': childId}),
    );
    print(response);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['token']; // adapte selon la réponse de ton backend
    } else {
      return null;
    }
  }
}
