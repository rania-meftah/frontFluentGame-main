import 'child_model.dart'; // Assure-toi que ce modèle existe

class ParentModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final List<ChildModel> children;

  ParentModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.children = const [],
  });

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      children:
          (json['children'] as List<dynamic>?)
              ?.map((c) => ChildModel.fromJson(c))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'children': children.map((c) => c.toJson()).toList(),
  };
}
