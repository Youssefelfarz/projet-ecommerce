import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';

// Temporary shared order storage, for this application session only.
class OrderController extends ChangeNotifier {
  OrderController();

  static final OrderController instance = OrderController();
  final List<ShopOrder> _orders = [];
  int _nextId = 1;

  List<ShopOrder> get orders => List<ShopOrder>.unmodifiable(_orders);

  ShopOrder placeOrder({
    required String client,
    required String telephone,
    required String adresse,
    required List<CartItem> items,
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Le panier est vide');
    }
    if (client.trim().isEmpty ||
        telephone.trim().isEmpty ||
        adresse.trim().isEmpty) {
      throw ArgumentError('Informations de livraison manquantes');
    }
    if (items.any(
      (item) =>
          item.quantity <= 0 || !item.unitPrice.isFinite || item.unitPrice < 0,
    )) {
      throw ArgumentError('Un article du panier est invalide');
    }

    final now = DateTime.now();
    final order = ShopOrder(
      id: 'CMD-${now.millisecondsSinceEpoch}-${_nextId++}',
      client: client.trim(),
      telephone: telephone.trim(),
      adresse: adresse.trim(),
      date: now,
      items: items,
    );

    _orders.insert(0, order);
    notifyListeners();
    return order;
  }
}
