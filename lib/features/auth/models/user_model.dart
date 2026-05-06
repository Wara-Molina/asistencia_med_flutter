// lib/features/auth/models/user_model.dart
class UserModel {
  final int id;
  final String name;
  final String email;
  final String rol;
  final String? codigoInstitucional;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.rol,
    this.codigoInstitucional,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    rol: json['rol'] ?? 'docente',
    codigoInstitucional: json['codigo_institucional'],
  );

  String get iniciales {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}