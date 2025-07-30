import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flutter_app/blocs/parent/parent_bloc.dart';
import 'package:my_flutter_app/blocs/parent/parent_event.dart';
import 'package:my_flutter_app/blocs/parent/parent_state.dart';
import 'package:my_flutter_app/models/user_model.dart';

class EditParentPage extends StatefulWidget {
  final String parentId;
  final String token;
  final UserModel parent;

  const EditParentPage({
    super.key,
    required this.parentId,
    required this.token,
    required this.parent,
  });

  @override
  State<EditParentPage> createState() => _EditParentPageState();
}

class _EditParentPageState extends State<EditParentPage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.parent.fullName);
    emailController = TextEditingController(text: widget.parent.email);
    phoneController = TextEditingController(text: widget.parent.phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: BlocListener<ParentBloc, ParentState>(
        listener: (context, state) {
          if (state is ParentLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Profile updated successfully ✅")),
            );

            Navigator.pushReplacementNamed(
              context,
              '/parent-profile',
              arguments: {'parentId': widget.parentId, 'token': widget.token},
            );
          } else if (state is ParentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Error: ${state.message} ❌")),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Full Name"),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email Address"),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "Phone Number"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  context.read<ParentBloc>().add(
                    UpdateParentEvent(
                      parentId: widget.parentId,
                      token: widget.token,
                      name: nameController.text,
                      email: emailController.text,
                      phone: phoneController.text,
                    ),
                  );
                },
                child: const Text("Save Changes"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
