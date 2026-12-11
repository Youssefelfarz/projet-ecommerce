import 'package:projet_ecommerce/pages/historique_commandes.dart';
import 'package:flutter/material.dart';
import 'package:projet_ecommerce/dev/cart_preview.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/order_controller.dart';
import 'package:projet_ecommerce/screens/administration/admin_dashboard.dart';
import 'package:projet_ecommerce/theme/shop_theme.dart';

void main() {
  runApp(const AdminPreviewApp());
}

class AdminPreviewApp extends StatelessWidget {
  const AdminPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Administration Preview',
      theme: ThemeData(
        scaffoldBackgroundColor: cartBeige,
        colorScheme: ColorScheme.fromSeed(seedColor: cartAubergine),
        appBarTheme: const AppBarTheme(
          backgroundColor: cartBeige,
          foregroundColor: cartDarkPurple,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: cartAubergine,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const AdminTestPage(),
    );
  }
}

class AdminTestPage extends StatelessWidget {
  const AdminTestPage({super.key});

  void _addTestOrder() {
    final orders = OrderController.instance;

    orders.placeOrder(
      client: 'Client Test',
      telephone: '0612345678',
      adresse: 'Agadir',
      items: const [
        CartItem(
          productId: 'preview-tshirt-classique',
          productName: 'T-shirt Classique',
          category: 'T-shirts',
          unitPrice: 99,
          size: 'M',
          color: 'Noir',
          quantity: 2,
          printText: 'Team Boutique',
          imageAsset: 'assets/images/produits/T-shirt_classique.png',
        ),

        CartItem(
          productId: 'preview-mug-lavande',
          productName: 'Mug Lavande',
          category: 'Mugs',
          unitPrice: 49,
          color: 'Lavande',
          imageAsset: 'assets/images/produits/Mug_Lavande.webp',
        ),

        CartItem(
          productId: 'preview-sac-noir',
          productName: 'Sac Noir',
          category: 'Sacs',
          unitPrice: 149,
          color: 'Noir',
          imageAsset: 'assets/images/produits/Sac_Noir.webp',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = OrderController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Test Administration')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListenableBuilder(
            listenable: orders,
            builder: (context, child) {
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(20),
                children: [
                  const Icon(
                    Icons.dashboard_outlined,
                    size: 70,
                    color: cartAubergine,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '${orders.totalOrders} commande(s)',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: cartDarkPurple,
                    ),
                  ),

                  Text(
                    formatPrice(orders.totalOrderValue),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, color: cartAubergine),
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminDashboard(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.dashboard),
                    label: const Text('Ouvrir le tableau de bord'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartTestPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Tester le parcours client'),
                  ),

                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoriqueCommandes(),
                        ),
                      );
                    },

                    icon: const Icon(Icons.receipt_long_outlined),

                    label: const Text('Tester mes commandes'),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: _addTestOrder,
                    child: const Text('Créer une commande de test'),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: orders.isEmpty
                        ? null
                        : () {
                            orders.updateStatus(
                              orders.orders.first.id,
                              OrderStatus.preparing,
                            );
                          },
                    child: const Text(
                      'Mettre la dernière commande en préparation',
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: orders.isEmpty
                        ? null
                        : () {
                            orders.updateStatus(
                              orders.orders.first.id,
                              OrderStatus.delivered,
                            );
                          },
                    child: const Text(
                      'Marquer la dernière commande comme livrée',
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: orders.isEmpty
                        ? null
                        : () {
                            orders.updateStatus(
                              orders.orders.first.id,
                              OrderStatus.cancelled,
                            );
                          },
                    child: const Text('Annuler la dernière commande'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
