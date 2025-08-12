import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/parent/parent_bloc.dart';
import 'package:my_flutter_app/blocs/parent/parent_event.dart';
import 'package:my_flutter_app/blocs/parent/parent_state.dart';
import 'package:my_flutter_app/utils.dart';
import 'package:my_flutter_app/widgets/build_avatar.dart'; // ou le chemin correct

class ParentProfilePage extends StatefulWidget {
  final String parentId;
  final String token;

  const ParentProfilePage({
    super.key,
    required this.parentId,
    required this.token,
  });

  @override
  State<ParentProfilePage> createState() => _ParentProfilePageState();
}

class _ParentProfilePageState extends State<ParentProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<ParentBloc>().add(
      LoadParentData(widget.parentId, widget.token),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("👤 Parent Profile")),
      body: BlocBuilder<ParentBloc, ParentState>(
        builder: (context, state) {
          if (state is ParentLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ParentLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 👨‍👩‍👧‍👦 Family image
                  Image.asset('assets/images/family1.png', height: 140),
                  const SizedBox(height: 20),

                  // 🎯 Parent info with edit button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("👤 Name: ${state.parent.name}"),
                          Text("✉️ Email: ${state.parent.email}"),
                          Text("📞 Phone: ${state.parent.phone}"),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/edit-parent',
                            arguments: {
                              'parentId': widget.parentId,
                              'token': widget.token,
                              'parent': state.parent,
                            },
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "👶 Children:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.children.length,
                    itemBuilder: (context, index) {
                      final child = state.children[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey.shade200,
                            // si avatar dispo -> charge l'image, sinon null
                            foregroundImage:
                                (child.avatar != null &&
                                        child.avatar!.isNotEmpty)
                                    ? NetworkImage(
                                      fixUrl(child.avatar!),
                                    ) // ou FileImage/AssetImage selon ton cas
                                    : null,

                            child:
                                child.avatar == null
                                    ? const Icon(Icons.person)
                                    : null,
                          ),
                          title: Text(child.name),
                          subtitle: Text(
                            "🎂 Age: ${child.age} | 📚 Level: ${child.currentLevel ?? 'N/A'}",
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/child-recap',
                              arguments: {'child': child},
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          } else if (state is ParentError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
