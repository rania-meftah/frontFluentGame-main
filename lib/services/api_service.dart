import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class ApiService {
  // ✅ Récupérer le profil parent (GET /api/user/:id)
  static Future<Map<String, dynamic>> getParentProfile(
    String parentId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/auth/parent-profile'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      if (body['data'] != null || body['parent'] != null) {
        final userData = body['data'] ?? body['parent'];
        return Map<String, dynamic>.from(userData);
      } else {
        throw Exception("⚠️ Données utilisateur manquantes");
      }
    }

    throw Exception(
      "❌ Erreur chargement parent (status: ${response.statusCode})",
    );
  }

  // ✅ Récupérer les enfants du parent (GET /api/parent/:id/children)
  static Future<List<Map<String, dynamic>>> getParentChildren(
    String parentId,
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/children/parent/$parentId/children'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(
        jsonDecode(response.body)['children'],
      );
    }
    throw Exception("Erreur chargement enfants");
  }

  // ✅ Mettre à jour le profil parent (PUT /api/user/:id)
  static Future<Map<String, dynamic>> updateParentProfile({
    required String parentId,
    required String token,
    required String name,
    required String email,
    required String telephone,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/user/$parentId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({"Nom": name, "Email": email, "telephone": telephone}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return body['data']; // ✅ Données utilisateur à jour
    }

    throw Exception('❌ Échec de la mise à jour du parent');
  }
}
