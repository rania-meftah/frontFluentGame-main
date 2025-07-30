import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_flutter_app/blocs/domaine/domaine_bloc.dart';
import 'package:my_flutter_app/blocs/lesson/lesson_bloc.dart';
import 'package:my_flutter_app/blocs/lesson/lesson_event.dart';
import 'package:my_flutter_app/constants.dart';
import 'package:my_flutter_app/repositories/DomaineRepository.dart';
import 'package:my_flutter_app/repositories/lesson_repository.dart';
import 'package:my_flutter_app/repositories/children_repository.dart';
import 'package:my_flutter_app/views/LessonPronunciationPage.dart';
import 'package:my_flutter_app/views/ReadyPage.dart';

class HomeChildPage extends StatefulWidget {
  const HomeChildPage({super.key});

  @override
  State<HomeChildPage> createState() => _HomeChildPageState();
}

class _HomeChildPageState extends State<HomeChildPage> {
  String childName = '';
  String childLevel = '';
  String? avatarImage;

  final ChildrenRepository _childrenRepo = ChildrenRepository();

  @override
  void initState() {
    super.initState();
    _loadChildData();
  }

  Future<void> _loadChildData() async {
    try {
      final childData = await _childrenRepo.fetchActiveChildProfile();
      setState(() {
        childName = childData['name'] ?? 'Child';
        childLevel = "Level ${childData['level'] ?? 1}";
        avatarImage = childData['avatar'];
      });
    } catch (e) {
      const storage = FlutterSecureStorage();
      final name = await storage.read(key: 'child_name');
      final level = await storage.read(key: 'child_level');
      final avatar = await storage.read(key: 'child_avatar');
      setState(() {
        childName = name ?? 'Child';
        childLevel = level ?? 'Level 1';
        avatarImage = avatar;
      });
    }
  }

  Future<void> _onDomainSelected(
    BuildContext context,
    String domainId,
    String languageId,
  ) async {
    const storage = FlutterSecureStorage();
    final safeKey = 'domain_visited_${Uri.encodeComponent(domainId)}';
    final visitedRaw = await storage.read(key: safeKey);
    final alreadyVisited = visitedRaw != null && visitedRaw == 'true';

    final lessonType =
        domainId.contains('pronon') ? 'pronunciation' : 'paragraph';

    try {
      // ✅ Envoie la sélection
      await _childrenRepo.selectDomainForChild(domainId, languageId);

      // ✅ Recharge à jour le profil (pour level & currentDomain à jour)
      final updatedChild = await _childrenRepo.fetchActiveChildProfile();

      final updatedLevel = updatedChild['level'] ?? 'Easy';

      print("📌 Niveau actuel après sélection : $updatedLevel");

      // 🧠 MAJ le niveau dans le local storage si tu veux
      await storage.write(key: 'child_level', value: updatedLevel);

      // ✅ Navigue vers la bonne page
      if (alreadyVisited) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => BlocProvider(
                  create: (_) => LessonBloc(LessonRepository()),
                  child: LessonPronunciationPage(
                    domainId: domainId,
                    lessonNumber: 1,
                    level: updatedLevel, 
                  ),
                ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => ReadyPage(
                  domainId: domainId,
                  level: updatedLevel,
                  lessonType: lessonType,
                ),
          ),
        );
      }
    } catch (e) {
      print("❌ Erreur lors de la sélection du domaine : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DomaineBloc(DomaineRepository())..add(LoadDomaines()),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocBuilder<DomaineBloc, DomaineState>(
          builder: (context, state) {
            if (state is DomaineLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DomaineLoaded) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👧 HEADER
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundImage:
                              avatarImage != null
                                  ? AssetImage('assets/avatars/$avatarImage')
                                  : null,
                          child:
                              avatarImage == null
                                  ? const Icon(Icons.person, size: 30)
                                  : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Hey $childName",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  childLevel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),
                    const Text(
                      "What exactly do you want to learn?",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 0.9,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        children:
                            state.domaines.map((domaine) {
                              return GestureDetector(
                                onTap:
                                    () => _onDomainSelected(
                                      context,
                                      domaine.id,
                                      domaine.languageId,
                                    ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.3),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (domaine.image.isNotEmpty)
                                        Image.network(
                                          baseUrl + domaine.image,
                                          height: 80,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const Icon(
                                              Icons.broken_image,
                                              size: 50,
                                            );
                                          },
                                        ),
                                      const SizedBox(height: 12),
                                      Text(
                                        domaine.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is DomaineError) {
              return Center(child: Text("Error: ${state.message}"));
            } else {
              return const SizedBox();
            }
          },
        ),
      ),
    );
  }
}
