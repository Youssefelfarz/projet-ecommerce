import 'package:flutter/material.dart';

import '../state/auth_controller.dart';
import '../screen/auth/LoginPage.dart';
import '../screen/home/HomePage.dart';
import '../screens/administration/admin_dashboard.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.instance;

    return ListenableBuilder(
      listenable: auth,

      builder: (context, child) {
        if (!auth.isLoggedIn) {
          return const LoginPage();
        }

        if (auth.isAdmin) {
          return const AdminDashboard();
        }

        return const HomePage();
      },
    );
  }
}
