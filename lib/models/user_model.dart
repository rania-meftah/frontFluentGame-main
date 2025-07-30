class UserModel {
  final String fullName;
  final String phone;
  final String email;
  final String password;

  UserModel({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    "name": fullName,
    "phone": phone,
    "email": email,
    "password": password,
  };

  // ✅ AJOUTE CECI
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      fullName: json['name'] ?? json['fullName'] ?? '',
      phone: json['phone'] ?? json['phone'] ?? '',
      email: json['email'] ?? json['email'] ?? '',
      password: json['password'] ?? json['password'] ?? '',
    );
  }
}
