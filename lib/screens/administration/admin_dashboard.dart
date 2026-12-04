import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/order_controller.dart';
import 'package:projet_ecommerce/theme/shop_theme.dart';
import 'package:projet_ecommerce/screens/administration/liste_produit.dart';
import 'package:projet_ecommerce/screens/administration/liste_commande.dart';

class AdminDashboard extends StatelessWidget {
  final OrderController? controller;

  const AdminDashboard({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    final orders = controller ?? OrderController.instance;

    return Scaffold(
      backgroundColor: cartBeige,
      appBar: AppBar(
        backgroundColor: cartBeige,
        foregroundColor: cartDarkPurple,
        elevation: 0,
        title: const Text(
          'Administration',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: orders,
          builder: (context, child) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 20),

                    _buildStatistics(orders),

                    const SizedBox(height: 12),

                    _buildTotalValue(orders),

                    const SizedBox(height: 24),

                    _sectionTitle('Gestion de la boutique'),

                    const SizedBox(height: 12),

                    _buildManagement(context),

                    const SizedBox(height: 24),

                    _sectionTitle('Commandes récentes'),

                    const SizedBox(height: 12),

                    _buildRecentOrders(orders),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Dashboard header.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cartAubergine,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Vue d'ensemble de votre boutique",
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // Section titles.
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: cartDarkPurple,
      ),
    );
  }

  // Dynamic order statistics.
  Widget _buildStatistics(OrderController orders) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: constraints.maxWidth >= 650 ? 4 : 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          mainAxisExtent: 145,
          children: [
            _StatisticCard(
              title: 'Commandes',
              value: '${orders.totalOrders}',
              icon: Icons.shopping_cart_outlined,
            ),

            _StatisticCard(
              title: 'En attente',
              value: '${orders.pendingOrders}',
              icon: Icons.access_time,
            ),

            _StatisticCard(
              title: 'En cours',
              value: '${orders.preparingOrders + orders.shippedOrders}',
              icon: Icons.local_shipping_outlined,
            ),

            _StatisticCard(
              title: 'Livrées',
              value: '${orders.deliveredOrders}',
              icon: Icons.check_circle_outline,
            ),
          ],
        );
      },
    );
  }

  // Total value of orders, excluding cancelled orders.
  Widget _buildTotalValue(OrderController orders) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cartBeige,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 30,
              color: cartAubergine,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Valeur totale des commandes',
                  style: TextStyle(color: cartDarkPurple, fontSize: 15),
                ),

                const SizedBox(height: 6),

                Text(
                  formatPrice(orders.totalOrderValue),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: cartAubergine,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Navigation to Yasmine's administration screens.
  Widget _buildManagement(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ManagementCard(
            title: 'Produits',
            subtitle: 'Gérer le catalogue',
            icon: Icons.inventory_2_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ListeProduits()),
              );
            },
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _ManagementCard(
            title: 'Commandes',
            subtitle: 'Gérer les commandes',
            icon: Icons.receipt_long_outlined,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ListeCommandes()),
              );
            },
          ),
        ),
      ],
    );
  }

  // Display the five most recent orders.
  Widget _buildRecentOrders(OrderController orders) {
    final recent = orders.recentOrders(limit: 5);

    if (recent.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 42, color: cartDarkPurple),

            SizedBox(height: 12),

            Text(
              'Aucune commande pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(color: cartDarkPurple),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (int i = 0; i < recent.length; i++) ...[
            if (i > 0) const Divider(height: 24),

            _RecentOrderTile(order: recent[i]),
          ],
        ],
      ),
    );
  }
}

// Shared card appearance.
BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    boxShadow: const [
      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
    ],
  );
}

// Statistics card.
class _StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatisticCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 30, color: cartAubergine),

          Text(
            title,
            style: const TextStyle(color: cartDarkPurple, fontSize: 14),
          ),

          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: cartDarkPurple,
            ),
          ),
        ],
      ),
    );
  }
}

// Navigation card.
class _ManagementCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ManagementCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(icon, size: 36, color: cartAubergine),

                const SizedBox(height: 12),

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: cartDarkPurple,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Recent order information.
class _RecentOrderTile extends StatelessWidget {
  final ShopOrder order;

  const _RecentOrderTile({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange.shade800;

      case OrderStatus.preparing:
        return Colors.blue.shade700;

      case OrderStatus.shipped:
        return Colors.purple.shade600;

      case OrderStatus.delivered:
        return Colors.green.shade700;

      case OrderStatus.cancelled:
        return Colors.red.shade700;

      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.statut);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.id,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cartDarkPurple,
                ),
              ),

              const SizedBox(height: 4),

              Text(order.client),

              Text(
                '${order.unitCount} article(s)',
                style: const TextStyle(color: Colors.grey),
              ),

              Text(
                _formatDate(order.date),
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 6),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.statut,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        Text(
          formatPrice(order.total),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: cartAubergine,
          ),
        ),
      ],
    );
  }
}
