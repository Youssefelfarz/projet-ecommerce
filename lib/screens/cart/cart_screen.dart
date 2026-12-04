import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';

// Colors matching the customer home page.
const Color cartBeige = Color(0xFFFBF4F1);
const Color cartDarkPurple = Color(0xFF493653);
const Color cartAubergine = Color(0xFF5E2750);

const String kCurrency = 'MAD';

String formatPrice(double value) =>
    '${value.toStringAsFixed(2)} $kCurrency';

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
        backgroundColor: cartAubergine,
        content: Text(
          '"${item.productName}" retiré du panier',
        ),
      ),
    );
  }

  void _checkout() {
    // Checkout will be implemented in the next step.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: cartAubergine,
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
          backgroundColor: cartBeige,
          appBar: AppBar(
            backgroundColor: cartBeige,
            foregroundColor: cartDarkPurple,
            elevation: 0,
            title: const Text(
              'Mon panier',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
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
        constraints: const BoxConstraints(
          maxWidth: 700,
        ),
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
            _buildSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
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
              Flexible(
                child: Text(
                  'Total ($_unitCount article${_unitCount > 1 ? 's' : ''})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: cartDarkPurple,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatPrice(_total),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: cartAubergine,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cartAubergine,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _checkout,
              child: const Text(
                'Passer la commande',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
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
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 72,
              color: cartDarkPurple,
            ),
            SizedBox(height: 12),
            Text(
              'Votre panier est vide',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: cartDarkPurple,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Ajoutez des produits pour commencer.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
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
    const bold = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
      color: cartDarkPurple,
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
          _buildThumbnail(),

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
                      color: cartAubergine,
                      icon: const Icon(
                        Icons.delete_outline,
                      ),
                    ),
                  ],
                ),

                if (item.category != null)
                  Text(
                    item.category!,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                const SizedBox(height: 4),

                if (item.size != null)
                  Text('Taille : ${item.size}'),

                if (item.color != null)
                  Text('Couleur : ${item.color}'),

                if (item.hasPrintText)
                  Text(
                    'Texte à imprimer : "${item.printText!.trim()}"',
                  ),

                // Customer's design, separate from product picture.
                if (item.hasPrintImage) ...[
                  const SizedBox(height: 6),
                  const Text('Image à imprimer :'),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      item.printImage!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (context, error, stackTrace) =>
                              const Icon(
                        Icons.broken_image_outlined,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 6),

                Text(
                  'Prix unitaire : ${formatPrice(item.unitPrice)}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment:
                      WrapCrossAlignment.center,
                  runSpacing: 4,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Diminuer',
                          color: cartAubergine,
                          onPressed: item.quantity > 1
                              ? onDecrease
                              : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),
                        Text(
                          '${item.quantity}',
                          style: bold,
                        ),
                        IconButton(
                          tooltip: 'Augmenter',
                          color: cartAubergine,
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
                        color: cartAubergine,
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

  // Original product picture.
  Widget _buildThumbnail() {
    const fallback = Icon(
      Icons.image_outlined,
      color: cartDarkPurple,
      size: 32,
    );

    Widget assetPicture() {
      if (item.imageAsset == null ||
          item.imageAsset!.isEmpty) {
        return fallback;
      }

      return Image.asset(
        item.imageAsset!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) =>
            fallback,
      );
    }

    Widget picture = assetPicture();

    // Administrator-uploaded pictures have priority.
    if (item.productImage != null) {
      picture = Image.memory(
        item.productImage!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) =>
            assetPicture(),
      );
    }

    return Container(
      width: 90,
      height: 90,
      padding: const EdgeInsets.all(6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cartBeige,
        borderRadius: BorderRadius.circular(12),
      ),
      child: picture,
    );
  }
}