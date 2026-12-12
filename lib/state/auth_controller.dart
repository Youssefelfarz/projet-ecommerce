import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController() {
    // Temporary demonstration accounts.
    const admin = AppUser(
      id: 'USER-1',
      nom: 'Administrateur',
      email: 'admin@example.com',
      role: UserRole.admin,
    );

    const client = AppUser(
      id: 'USER-2',
      nom: 'Client Test',
      email: 'client@example.com',
      role: UserRole.client,
    );

    _users.addAll([admin, client]);

    // Demo passwords only. Replace with backend authentication.
    _demoPasswords[admin.id] = 'Admin123';
    _demoPasswords[client.id] = 'Client123';
  }

  static final AuthController instance = AuthController();

  final List<AppUser> _users = [];

  // Temporary in-memory credentials.
  final Map<String, String> _demoPasswords = {};

  int _nextId = 3;

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.isAdmin ?? false;

  bool get isClient => _currentUser?.isClient ?? false;

  String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  bool _validEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  AppUser? _findByEmail(String email) {
    final normalized = _normalizeEmail(email);

    for (final user in _users) {
      if (user.email == normalized) {
        return user;
      }
    }

    return null;
  }

  // Register a new customer account.
  AppUser register({
    required String nom,
    required String email,
    required String password,
  }) {
    final normalizedEmail = _normalizeEmail(email);

    if (nom.trim().isEmpty) {
      throw ArgumentError('Please enter your name.');
    }

    if (!_validEmail(normalizedEmail)) {
      throw ArgumentError('Please enter a valid email.');
    }

    if (password.length < 6) {
      throw ArgumentError('Password must contain at least 6 characters.');
    }

    if (_findByEmail(normalizedEmail) != null) {
      throw ArgumentError('An account already exists with this email.');
    }

    final user = AppUser(
      id: 'USER-${_nextId++}',
      nom: nom.trim(),
      email: normalizedEmail,

      // Registration always creates a customer.
      role: UserRole.client,
    );

    _users.add(user);
    _demoPasswords[user.id] = password;

    return user;
  }

  // Login with an existing account.
  bool login({required String email, required String password}) {
    if (_currentUser != null) return false;

    final user = _findByEmail(email);

    if (user == null) {
      return false;
    }

    if (_demoPasswords[user.id] != password) {
      return false;
    }

    _currentUser = user;

    notifyListeners();

    return true;
  }

  // Update the currently connected user's profile.
  void updateProfile({
    required String nom,
    required String email,
    required String telephone,
    required String adresse,
  }) {
    final current = _currentUser;

    if (current == null) {
      throw ArgumentError('Aucun utilisateur connecté.');
    }

    final normalizedEmail = _normalizeEmail(email);

    if (nom.trim().isEmpty) {
      throw ArgumentError('Veuillez saisir votre nom.');
    }

    if (!_validEmail(normalizedEmail)) {
      throw ArgumentError('Adresse email invalide.');
    }

    final existing = _findByEmail(normalizedEmail);

    if (existing != null && existing.id != current.id) {
      throw ArgumentError('Cette adresse email est déjà utilisée.');
    }

    final updated = current.copyWith(
      nom: nom.trim(),
      email: normalizedEmail,
      telephone: telephone.trim(),
      adresse: adresse.trim(),
    );

    final index = _users.indexWhere((user) => user.id == current.id);

    _users[index] = updated;
    _currentUser = updated;

    notifyListeners();
  }

  // End the current user session.
  void logout() {
    if (_currentUser == null) return;

    _currentUser = null;

    notifyListeners();
  }
}
