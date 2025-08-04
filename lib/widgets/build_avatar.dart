import 'package:flutter/material.dart';
import '../constants.dart'; // contient baseUrl

Widget buildAvatar(String avatarName, {double size = 70}) {
  // ✅ 1. Si avatar vide → afficher une icône de profil
  if (avatarName.isEmpty) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.orange.shade100,
      ),
      child: Icon(Icons.person, size: size * 0.6, color: Colors.orange),
    );
  }

  // ✅ 2. Si avatar est une URL complète ou une image backend
  if (avatarName.startsWith('http') || avatarName.startsWith('/uploads')) {
    return ClipOval(
      child: Image.network(
        avatarName.startsWith('http') ? avatarName : '$baseUrl$avatarName',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.shade100,
              ),
              child: Icon(Icons.person, size: size * 0.6, color: Colors.orange),
            ),
      ),
    );
  }

  // ✅ 3. Sinon, image locale dans assets
  return ClipOval(
    child: Image.asset(
      'assets/avatars/$avatarName',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder:
          (_, __, ___) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.orange.shade100,
            ),
            child: Icon(Icons.person, size: size * 0.6, color: Colors.orange),
          ),
    ),
  );
}
