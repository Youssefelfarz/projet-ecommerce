import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/product_controller.dart';

class OrderController extends ChangeNotifier {
  OrderController({ProductController? productController})
    : _products = productController;

  static final OrderController instance = OrderController(
    productController: ProductController.instance,
  );

  final ProductController? _products;

  final List<ShopOrder> _orders = [];

  int _nextId = 1;

  List<ShopOrder> get orders => List<ShopOrder>.unmodifiable(_orders);

  bool get isEmpty => _orders.isEmpty;

  int get totalOrders => _orders.length;

  int get pendingOrders => countByStatus(OrderStatus.pending);

  int get preparingOrders => countByStatus(OrderStatus.preparing);

  int get shippedOrders => countByStatus(OrderStatus.shipped);

  int get deliveredOrders => countByStatus(OrderStatus.delivered);

  int get cancelledOrders => countByStatus(OrderStatus.cancelled);

  int get activeOrders => pendingOrders + preparingOrders + shippedOrders;

  double get totalOrderValue {
    return _orders
        .where((order) => !order.isCancelled)
        .fold(0.0, (sum, order) => sum + order.total);
  }

  double get deliveredOrderValue {
    return _orders
        .where((order) => order.isDelivered)
        .fold(0.0, (sum, order) => sum + order.total);
  }

  int get totalOrderedProducts {
    return _orders
        .where((order) => !order.isCancelled)
        .fold(0, (sum, order) => sum + order.unitCount);
  }

  ShopOrder placeOrder({
    String? userId,
    required String client,
    required String telephone,
    required String adresse,
    required List<CartItem> items,
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Le panier est vide');
    }

    if (userId != null && userId.trim().isEmpty) {
      throw ArgumentError('Identifiant utilisateur invalide');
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

    _products?.validateStock(items);

    final now = DateTime.now();

    final order = ShopOrder(
      id: 'CMD-${now.millisecondsSinceEpoch}-$_nextId',
      userId: userId,
      client: client.trim(),
      telephone: telephone.trim(),
      adresse: adresse.trim(),
      date: now,
      statut: OrderStatus.pending,
      items: items,
    );

    _products?.deductStock(order.items);

    _nextId++;

    _orders.insert(0, order);

    notifyListeners();

    return order;
  }

  ShopOrder? getOrderById(String id) {
    for (final order in _orders) {
      if (order.id == id) {
        return order;
      }
    }

    return null;
  }

  List<ShopOrder> ordersByUser(String userId) {
    if (userId.trim().isEmpty) {
      return const [];
    }

    return List<ShopOrder>.unmodifiable(
      _orders.where((order) => order.userId == userId),
    );
  }

  List<ShopOrder> ordersByStatus(String statut) {
    if (statut == 'Toutes') {
      return orders;
    }

    return List<ShopOrder>.unmodifiable(
      _orders.where((order) => order.statut == statut),
    );
  }

  int countByStatus(String statut) {
    return ordersByStatus(statut).length;
  }

  List<ShopOrder> recentOrders({int limit = 5}) {
    if (limit <= 0) {
      return [];
    }

    return List<ShopOrder>.unmodifiable(_orders.take(limit));
  }

  bool updateStatus(String id, String newStatus) {
    if (!OrderStatus.values.contains(newStatus)) {
      return false;
    }

    final index = _orders.indexWhere((order) => order.id == id);

    if (index == -1) {
      return false;
    }

    final order = _orders[index];

    if (order.statut == newStatus) {
      return true;
    }

    if (order.isCancelled) {
      return false;
    }

    if (newStatus == OrderStatus.cancelled &&
        (order.statut == OrderStatus.shipped || order.isDelivered)) {
      return false;
    }

    final updated = order.copyWith(statut: newStatus);

    _orders[index] = updated;

    if (newStatus == OrderStatus.cancelled) {
      _products?.restoreStock(order.items);
    }

    notifyListeners();

    return true;
  }
}
