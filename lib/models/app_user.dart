import 'package:flutter/foundation.dart';

class UserRole {
  static const String client = 'client';
  static const String admin = 'admin';
}

@immutable
class AppUser {
  final String id;
  final String nom;
  final String email;
  final String role;
  final String telephone;
  final String adresse;

  const AppUser({
    required this.id,
    required this.nom,
    required this.email,
    this.role = UserRole.client,
    this.telephone = '',
    this.adresse = '',
  });

  bool get isAdmin => role == UserRole.admin;

  bool get isClient => role == UserRole.client;

  AppUser copyWith({
    String? nom,
    String? email,
    String? telephone,
    String? adresse,
  }) {
    return AppUser(
      id: id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      role: role,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'role': role,
      'telephone': telephone,
      'adresse': adresse,
    };
  }
}
