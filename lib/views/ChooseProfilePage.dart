// ... imports
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_flutter_app/blocs/children/children_bloc.dart';
import 'package:my_flutter_app/blocs/children/children_event.dart';
import 'package:my_flutter_app/blocs/children/children_state.dart';
import 'package:my_flutter_app/repositories/children_repository.dart';
import '../constants.dart';

class ChooseProfilePage extends StatefulWidget {
  const ChooseProfilePage({super.key});

  @override
  State<ChooseProfilePage> createState() => _ChooseProfilePageState();
}

class _ChooseProfilePageState extends State<ChooseProfilePage>
    with SingleTickerProviderStateMixin {
  String? parentId;
  String? token;
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final storedToken = await storage.read(key: 'auth_token');
    final storedParentId = await storage.read(key: 'parent_id');

    if (!mounted) return;

    if (storedToken != null && storedParentId != null) {
      setState(() {
        token = storedToken;
        parentId = storedParentId;
      });

      context.read<ChildrenBloc>().add(
        LoadChildren(storedParentId, storedToken),
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

Future<void> switchToChild(String childId) async {
  String? childToken = await storage.read(key: 'child_token_$childId');
  if (childToken == null) {
    // Appel au repository pour login
    final repo = ChildrenRepository();
    childToken = await repo.childLogin(childId: childId);
    if (childToken == null) {
      throw Exception("❌ Impossible de se connecter à ce profil enfant.");
    }
    await storage.write(key: 'child_token_$childId', value: childToken);
  }
  await storage.write(key: 'child_token', value: childToken);
  await storage.write(key: 'active_child_id', value: childId);
  print("✅ Token enfant activé pour $childId");
}

  Future<void> _confirmAndDeleteChild(String childId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Supprimer le profil ?"),
            content: const Text(
              "Êtes-vous sûr de vouloir supprimer ce profil ?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Non"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Oui"),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      context.read<ChildrenBloc>().add(
        DeleteChildEvent(childId, parentId!, token!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    if (token == null || parentId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("👧 Choose a Profile"),
        backgroundColor: const Color.fromARGB(255, 255, 174, 99),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 28),
            tooltip: "Mon Profil",
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/parent-profile',
                arguments: {'parentId': parentId, 'token': token},
              );
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFFF8F0),
      body: BlocBuilder<ChildrenBloc, ChildrenState>(
        builder: (context, state) {
          if (state is ChildrenLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ChildrenLoaded) {
            final children = state.children;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "🌸 Your Children:",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile ? 2 : 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: children.length + 1,
                      itemBuilder: (context, index) {
                        if (index < children.length) {
                          final child = children[index];

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade300,
                                  blurRadius: 8,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    try {
                                      await switchToChild(child.id);

                                      if (child.isFirstLogin) {
                                        Navigator.pushNamed(
                                          context,
                                          '/user-home',
                                          arguments: {
                                            'childId': child.id,
                                            'parentId': parentId,
                                            'childName': child.name,
                                            'isFirstLogin': true,
                                          },
                                        );
                                      } else if (child.avatar == null ||
                                          child.avatar!.isEmpty) {
                                        Navigator.pushNamed(
                                          context,
                                          '/choose-avatar',
                                          arguments: {
                                            'childId': child.id,
                                            'parentId': parentId,
                                          },
                                        );
                                      } else {
                                        Navigator.pushNamed(
                                          context,
                                          '/child-home',
                                          arguments: {
                                            'childId': child.id,
                                            'parentId': parentId,
                                            'childName': child.name,
                                            'isFirstLogin': false,
                                          },
                                        );
                                      }
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Erreur sélection profil : $e",
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: const Color.fromARGB(
                                          255,
                                          255,
                                          174,
                                          99,
                                        ),
                                        radius: 40,
                                        backgroundImage:
                                            child.avatar != null
                                                ? NetworkImage(
                                                  '$baseUrl${child.avatar!}',
                                                )
                                                : null,
                                        child:
                                            child.avatar == null
                                                ? const Icon(
                                                  Icons.person,
                                                  size: 40,
                                                  color: Colors.white,
                                                )
                                                : null,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        child.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => _confirmAndDeleteChild(child.id),
                                  child: AnimatedScale(
                                    duration: const Duration(milliseconds: 150),
                                    scale: 1.0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.delete,
                                        size: 20,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/add-child',
                                arguments: {
                                  'parentId': parentId,
                                  'token': token,
                                },
                              ).then((result) {
                                if (result == true && mounted) {
                                  context.read<ChildrenBloc>().add(
                                    LoadChildren(parentId!, token!),
                                  );
                                }
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 255, 174, 99),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          } else if (state is ChildrenError) {
            return Center(child: Text("Error: ${state.message}"));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
