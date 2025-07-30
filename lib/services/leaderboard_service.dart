import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:my_flutter_app/constants.dart';
import 'package:my_flutter_app/models/LeaderboardChildModel.dart';

class LeaderboardService {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  Future<List<LeaderboardChild>> getLeaderboard({String period = "all"}) async {
    final token = await storage.read(
      key: 'child_token',
    ); // ✅ récupère comme dans ton autre code

    if (token == null) {
      throw Exception("Token manquant. Veuillez vous connecter.");
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/children/leaderboard?period=$period'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      print("✅ Données reçues du backend:");
      print(response.body); // 🔍 Affiche les données JSON

      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaderboardChild.fromJson(json)).toList();
    } else {
      print("Erreur backend: ${response.statusCode}");
      print("Message: ${response.body}");
      throw Exception("Erreur lors du chargement du classement");
    }
  }
}
