import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:projet_ecommerce/main.dart';
import 'package:projet_ecommerce/state/auth_controller.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';
import 'package:projet_ecommerce/screen/auth/login_page.dart';
import 'package:projet_ecommerce/screen/home/home_page.dart';
import 'package:projet_ecommerce/screens/administration/admin_dashboard.dart';

void main() {
  final auth = AuthController.instance;

  setUp(() {
    auth.logout();
    CartController.instance.clear();
  });

  tearDown(() {
    auth.logout();
    CartController.instance.clear();
  });

  testWidgets('Application starts on login page', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Login form contains email and password fields', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Customer session opens home page', (tester) async {
    auth.login(email: 'client@example.com', password: 'Client123');

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('Administrator session opens dashboard', (tester) async {
    auth.login(email: 'admin@example.com', password: 'Admin123');

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboard), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('Logout returns to login page', (tester) async {
    auth.login(email: 'admin@example.com', password: 'Admin123');

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(AdminDashboard), findsOneWidget);

    auth.logout();

    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(AdminDashboard), findsNothing);
  });
}
