import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class ApiService {
  // ✅ Récupérer le profil parent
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

  // ✅ Récupérer les enfants du parent (nouvelle version sans parentId dans l’URL)
  static Future<List<Map<String, dynamic>>> getParentChildren(
    String token,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/children'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(body['children']);
    }

    throw Exception(
      "❌ Erreur chargement enfants (status: ${response.statusCode})",
    );
  }

  // ✅ Mettre à jour le profil parent
  static Future<Map<String, dynamic>> updateParentProfile({
    required String parentId,
    required String token,
    required String name,
    required String email,
    required String phone,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/user/$parentId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({"name": name, "email": email, "phone": phone}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return body['user'];
    }

    throw Exception('❌ Échec de la mise à jour du parent');
  }
}
