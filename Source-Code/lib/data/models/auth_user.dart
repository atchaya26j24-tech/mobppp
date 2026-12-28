import 'package:dropora/data/models/user_role.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.role = UserRole.member,
    this.bio = '',
    this.phone = '',
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String bio;
  final String phone;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'G';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AuthUser copyWith({
    String? id,
    String? fullName,
    String? email,
    UserRole? role,
    String? bio,
    String? phone,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
    );
  }
}
