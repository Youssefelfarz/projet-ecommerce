import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';

const String kCurrency = 'MAD';

String formatPrice(double value) =>
    '${value.toStringAsFixed(2)} $kCurrency';

// Cart screen connected to the shared controller.
class CartScreen extends StatefulWidget {
  final CartController? controller;

  const CartScreen({
    super.key,
    this.controller,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartController get _cart =>
      widget.controller ?? CartController.instance;

  List<CartItem> get _items => _cart.items;

  double get _total => _cart.total;

  int get _unitCount => _cart.unitCount;

  void _increase(String lineId) {
    _cart.increase(lineId);
  }

  void _decrease(String lineId) {
    _cart.decrease(lineId);
  }

  void _remove(CartItem item) {
    _cart.remove(item.lineId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${item.productName}" retiré du panier',
        ),
      ),
    );
  }

  void _checkout() {
    // Checkout is a later step.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Passage à la commande : à venir'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _cart,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mon panier'),
            actions: [
              if (!_cart.isEmpty)
                IconButton(
                  tooltip: 'Vider le panier',
                  icon: const Icon(
                    Icons.remove_shopping_cart_outlined,
                  ),
                  onPressed: _cart.clear,
                ),
            ],
          ),
          body: _cart.isEmpty
              ? const _EmptyCart()
              : _buildCart(context),
        );
      },
    );
  }

  Widget _buildCart(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _items[index];

                  return _CartItemCard(
                    key: ValueKey(item.lineId),
                    item: item,
                    onIncrease: () => _increase(item.lineId),
                    onDecrease: () => _decrease(item.lineId),
                    onRemove: () => _remove(item),
                  );
                },
              ),
            ),
            _buildSummary(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total ($_unitCount article${_unitCount > 1 ? 's' : ''})',
              ),
              Text(
                formatPrice(_total),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _checkout,
              child: const Text('Passer la commande'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 72,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'Votre panier est vide',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text('Ajoutez des produits pour commencer.'),
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    const bold = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildThumbnail(colors),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        style: bold,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Retirer',
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),

                if (item.size != null)
                  Text('Taille : ${item.size}'),

                if (item.color != null)
                  Text('Couleur : ${item.color}'),

                if (item.hasPrintText)
                  Text(
                    'Texte à imprimer : "${item.printText!.trim()}"',
                  ),

                if (item.hasPrintImage)
                  const Text('Image à imprimer : fournie'),

                const SizedBox(height: 4),

                Text(
                  'Prix unitaire : ${formatPrice(item.unitPrice)}',
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 8),

                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Diminuer',
                          onPressed:
                              item.quantity > 1 ? onDecrease : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),
                        Text('${item.quantity}', style: bold),
                        IconButton(
                          tooltip: 'Augmenter',
                          onPressed: onIncrease,
                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      formatPrice(item.subtotal),
                      style: bold.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Temporary thumbnail until a common product image
  // representation is established.
  Widget _buildThumbnail(ColorScheme colors) {
    return Container(
      width: 72,
      height: 72,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: item.printImage == null
          ? Icon(
              Icons.checkroom_outlined,
              color: colors.primary,
            )
          : Image.memory(
              item.printImage!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.broken_image_outlined),
            ),
    );
  }
}