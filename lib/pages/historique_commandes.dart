import 'package:flutter/material.dart';

import '../state/auth_controller.dart';
import '../models/shop_order.dart';
import '../state/order_controller.dart';
import '../theme/shop_theme.dart';

class HistoriqueCommandes extends StatefulWidget {
  final OrderController? controller;

  const HistoriqueCommandes({super.key, this.controller});

  @override
  State<HistoriqueCommandes> createState() {
    return _HistoriqueCommandes();
  }
}

class _HistoriqueCommandes extends State<HistoriqueCommandes> {
  // Shared controllers.
  OrderController get _controller =>
      widget.controller ?? OrderController.instance;

  final AuthController _auth = AuthController.instance;
    @override
  void initState() {
    super.initState();
    _controller.loadFromServer(admin: false).catchError((_) {});
  }

  // Retrieve only the connected customer's orders.
  List<ShopOrder> get _commandesClient {
    final user = _auth.currentUser;

    if (user == null || !user.isClient) {
      return const [];
    }

    return _controller.ordersByUser(user.id);
  }

  String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // Display all products and personalizations
  // belonging to the selected order.
  void afficherDetails(ShopOrder commande) {
    final user = _auth.currentUser;

    // Verify order ownership before opening the dialog.
    if (user == null || !user.isClient || commande.userId != user.id) {
      return;
    }

    showDialog(
      context: context,

      builder: (context) {
        return ListenableBuilder(
          listenable: Listenable.merge([_controller, _auth]),

          builder: (context, child) {
            final actuelle = _controller.getOrderById(commande.id);

            final user = _auth.currentUser;

            // Verify ownership whenever the session
            // or order data changes.
            if (actuelle == null ||
                user == null ||
                !user.isClient ||
                actuelle.userId != user.id) {
              return AlertDialog(
                title: const Text('Accès refusé'),

                content: const Text("Cette commande n'est pas accessible."),

                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                ],
              );
            }

            return AlertDialog(
              title: Text('Commande ${actuelle.id}'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text('Date : ${formaterDate(actuelle.date)}'),

                    Text(
                      'Statut : ${actuelle.statut}',
                      style: TextStyle(
                        color: couleurStatut(actuelle.statut),
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Each product has its own configuration.
                    for (final article in actuelle.items) ...[
                      const Divider(),

                      Text(
                        'Produit : ${article.productName}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 10),

                      if (article.color != null)
                        Text('Couleur : ${article.color}'),

                      if (article.size != null)
                        Text('Taille : ${article.size}'),

                      Text('Quantité : ${article.quantity}'),

                      Text(
                        'Prix unitaire : '
                        '${formatPrice(article.unitPrice)}',
                      ),

                      Text(
                        'Message : '
                        '${article.hasPrintText ? article.printText : "Aucun message"}',
                      ),

                      if (article.printImage != null) ...[
                        const SizedBox(height: 10),

                        const Text('Image personnalisée :'),

                        const SizedBox(height: 8),

                        Image.memory(
                          article.printImage!,
                          height: 150,
                          fit: BoxFit.contain,

                          errorBuilder: (context, error, stackTrace) {
                            return const Text('Image introuvable');
                          },
                        ),
                      ],

                      const SizedBox(height: 10),

                      Text(
                        'Sous-total : '
                        '${formatPrice(article.subtotal)}',

                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],

                    const Divider(),

                    Text(
                      'Quantité totale : '
                      '${actuelle.unitCount}',
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Total : ${formatPrice(actuelle.total)}',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text('Fermer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Preserve Hala's original status colors.
  Color couleurStatut(String statut) {
    switch (statut) {
      case OrderStatus.delivered:
        return Colors.green;

      case OrderStatus.preparing:
        return Colors.orange;

      case OrderStatus.shipped:
        return Colors.purple;

      case OrderStatus.cancelled:
        return Colors.red;

      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F4),

      appBar: AppBar(
        title: const Text('Mes commandes'),
        backgroundColor: const Color(0xFFFDF8F4),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),

          child: ListenableBuilder(
            listenable: Listenable.merge([_controller, _auth]),

            builder: (context, child) {
              final commandes = _commandesClient;

              if (commandes.isEmpty) {
                return const Center(
                  child: Text("Vous n'avez pas encore de commandes."),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: commandes.length,

                itemBuilder: (context, index) {
                  final commande = commandes[index];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 16),

                    child: Padding(
                      padding: const EdgeInsets.all(18),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Commande ${commande.id}',

                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Flexible(
                                child: Text(
                                  commande.statut,

                                  style: TextStyle(
                                    color: couleurStatut(commande.statut),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Text(
                            'Date : '
                            '${formaterDate(commande.date)}',

                            style: const TextStyle(color: Colors.grey),
                          ),

                          const SizedBox(height: 15),

                          // Display the products in this order.
                          for (final article in commande.items) ...[
                            Text(
                              article.productName,

                              style: const TextStyle(fontSize: 16),
                            ),

                            Text('Quantité : ${article.quantity}'),

                            const SizedBox(height: 8),
                          ],

                          const SizedBox(height: 2),

                          Text(
                            'Total : '
                            '${formatPrice(commande.total)}',

                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),

                          const SizedBox(height: 15),

                          ElevatedButton.icon(
                            onPressed: () {
                              afficherDetails(commande);
                            },

                            icon: const Icon(Icons.visibility_outlined),

                            label: const Text('Voir les détails'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
