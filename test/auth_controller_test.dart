import 'package:flutter_test/flutter_test.dart';
import 'package:projet_ecommerce/models/app_user.dart';
import 'package:projet_ecommerce/state/auth_controller.dart';

void main() {
  late AuthController auth;

  setUp(() {
    auth = AuthController();
  });

  tearDown(() {
    auth.dispose();
  });

  test('Initial session is disconnected', () {
    expect(auth.isLoggedIn, false);
    expect(auth.currentUser, isNull);
  });

  test('Administrator can log in', () {
    final result = auth.login(email: 'admin@example.com', password: 'Admin123');

    expect(result, true);
    expect(auth.isLoggedIn, true);
    expect(auth.isAdmin, true);
  });

  test('Customer can log in', () {
    final result = auth.login(
      email: 'client@example.com',
      password: 'Client123',
    );

    expect(result, true);
    expect(auth.isClient, true);
    expect(auth.isAdmin, false);
  });

  test('Incorrect password is rejected', () {
    final result = auth.login(email: 'admin@example.com', password: 'wrong');

    expect(result, false);
    expect(auth.isLoggedIn, false);
  });

  test('Unknown account is rejected', () {
    final result = auth.login(
      email: 'unknown@example.com',
      password: 'Test123',
    );

    expect(result, false);
  });

  test('Registration creates a customer', () {
    final user = auth.register(
      nom: 'New Customer',
      email: 'new@example.com',
      password: 'Test123',
    );

    expect(user.role, UserRole.client);
    expect(user.id, isNotEmpty);
    expect(auth.isLoggedIn, false);

    expect(auth.login(email: 'new@example.com', password: 'Test123'), true);
  });

  test('Duplicate email is rejected', () {
    expect(
      () => auth.register(
        nom: 'Duplicate',
        email: 'CLIENT@example.com',
        password: 'Test123',
      ),
      throwsArgumentError,
    );
  });

  test('Invalid email is rejected', () {
    expect(
      () => auth.register(
        nom: 'Customer',
        email: 'invalid-email',
        password: 'Test123',
      ),
      throwsArgumentError,
    );
  });

  test('Short password is rejected', () {
    expect(
      () => auth.register(
        nom: 'Customer',
        email: 'new@example.com',
        password: '123',
      ),
      throwsArgumentError,
    );
  });

  test('Email is normalized during login', () {
    expect(
      auth.login(email: ' CLIENT@EXAMPLE.COM ', password: 'Client123'),
      true,
    );
  });

  test('Profile modification preserves user ID and role', () {
    auth.login(email: 'client@example.com', password: 'Client123');

    final id = auth.currentUser!.id;

    auth.updateProfile(
      nom: 'Updated Customer',
      email: 'updated@example.com',
      telephone: '0600000000',
      adresse: 'Agadir',
    );

    expect(auth.currentUser!.id, id);
    expect(auth.currentUser!.role, UserRole.client);
    expect(auth.currentUser!.nom, 'Updated Customer');
    expect(auth.currentUser!.adresse, 'Agadir');
  });

  test('Profile cannot use another account email', () {
    auth.login(email: 'client@example.com', password: 'Client123');

    expect(
      () => auth.updateProfile(
        nom: 'Customer',
        email: 'admin@example.com',
        telephone: '',
        adresse: '',
      ),
      throwsArgumentError,
    );
  });

  test('Logout clears the current session', () {
    auth.login(email: 'client@example.com', password: 'Client123');

    auth.logout();

    expect(auth.isLoggedIn, false);
    expect(auth.currentUser, isNull);
  });

  test('Session changes notify listeners', () {
    int notifications = 0;

    auth.addListener(() {
      notifications++;
    });

    auth.login(email: 'client@example.com', password: 'Client123');

    expect(notifications, 1);

    auth.logout();

    expect(notifications, 2);
  });
}
