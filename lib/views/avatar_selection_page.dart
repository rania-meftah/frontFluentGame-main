import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decode/jwt_decode.dart';

import 'package:my_flutter_app/blocs/language/language_bloc.dart';
import 'package:my_flutter_app/services/language_service.dart';
import 'package:my_flutter_app/views/select_language_page.dart';
import '../constants.dart';
import 'package:my_flutter_app/widgets/build_avatar.dart'; // ou le chemin correct

class AvatarSelectionPage extends StatefulWidget {
  final String childId;
  final String parentId;

  const AvatarSelectionPage({
    super.key,
    required this.childId,
    required this.parentId,
  });

  @override
  State<AvatarSelectionPage> createState() => _AvatarSelectionPageState();
}

class _AvatarSelectionPageState extends State<AvatarSelectionPage> {
  int? selectedAvatarIndex;
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  final List<String> avatarNames = [
    'avatar1.png',
    'avatar2.png',
    'avatar3.png',
    'avatar4.png',
    'avatar5.png',
    'avatar6.png',
    'avatar7.png',
    'avatar8.png',
    'avatar9.png',
  ];

  Future<void> updateAvatar(String avatarName) async {
    final token = await storage.read(key: 'auth_token');
    if (token == null) {
      print('❌ Token manquant !');
      return;
    }

    final payload = Jwt.parseJwt(token);
    print('🧩 Token payload: $payload');

    if (payload['type'] != 'parent') {
      print(
        '❌ Accès refusé : seul un parent peut modifier l’avatar d’un enfant',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Accès refusé : seul un parent peut faire cela."),
          ),
        );
      }
      return;
    }

    final url = Uri.parse('$baseUrl/api/children/${widget.childId}/settings');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'avatar': '/uploads/avatars/$avatarName', // ✅ Correction ici
          'isFirstLogin': false,
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Avatar mis à jour avec succès');

        // ✅ Sauvegarder l'avatar localement avec chemin complet
        await storage.write(
          key: 'child_avatar',
          value: '/uploads/avatars/$avatarName',
        );

        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("✅ Avatar mis à jour")));
        }
      } else if (response.statusCode == 403) {
        print('❌ Accès refusé : ${response.body}');
        if (context.mounted) {
          showDialog(
            context: context,
            builder:
                (_) => AlertDialog(
                  title: const Text("Accès interdit"),
                  content: const Text(
                    "Vous ne pouvez pas modifier cet avatar.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("OK"),
                    ),
                  ],
                ),
          );
        }
      } else {
        print('❌ Erreur inconnue : ${response.statusCode}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Erreur : ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      print('❌ Exception : $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Erreur réseau ou serveur")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Choisis ton avatar préféré 🎨',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GridView.builder(
                      itemCount: avatarNames.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedAvatarIndex = index;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color:
                                    selectedAvatarIndex == index
                                        ? const Color(0xFFF09935)
                                        : Colors.transparent,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: buildAvatar(avatarNames[index], size: 90),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF09935),
                      ),
                      onPressed: () async {
                        if (selectedAvatarIndex != null) {
                          final selectedAvatar =
                              avatarNames[selectedAvatarIndex!];
                          await updateAvatar(selectedAvatar);

                          if (!mounted) return;

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => BlocProvider(
                                    create:
                                        (_) => LanguageBloc(
                                          service: LanguageService(),
                                        ),
                                    child: SelectLanguagePage(
                                      childId: widget.childId,
                                    ),
                                  ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select an avatar."),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Continuer',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
