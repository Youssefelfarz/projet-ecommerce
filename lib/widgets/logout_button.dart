import 'package:flutter/material.dart';

import '../state/auth_controller.dart';
import '../state/cart_controller.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirme = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Déconnexion'),

          content: const Text('Voulez-vous vous déconnecter ?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text('Annuler'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text('Déconnexion'),
            ),
          ],
        );
      },
    );

    if (confirme != true || !context.mounted) {
      return;
    }

    // Prevent another customer from accessing
    // the previous customer's cart.
    CartController.instance.clear();

    // Close all secondary pages.
    Navigator.of(context).popUntil((route) => route.isFirst);

    // AuthGate automatically displays LoginPage.
     AuthController.instance.logoutRemote();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Déconnexion',

      icon: const Icon(Icons.logout),

      onPressed: () => _logout(context),
    );
  }
}
