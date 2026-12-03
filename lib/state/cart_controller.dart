import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';

class CartController extends ChangeNotifier {
  CartController();

  // Shared cart for the current application session.
  static final CartController instance = CartController();

  final List<CartItem> _items = [];

  int _nextId = 1;

  // Prevent other screens from directly modifying the list.
  List<CartItem> get items => List<CartItem>.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  double get total => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get unitCount => _items.fold(0, (sum, item) => sum + item.quantity);

  // Add a product configuration to the cart.
  void add(CartItem item) {
    if (item.quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero');
    }

    if (!item.unitPrice.isFinite || item.unitPrice < 0) {
      throw ArgumentError('Invalid unit price');
    }

    final index = _items.indexWhere(
      (existing) => existing.isSameConfiguration(item),
    );

    if (index != -1) {
      final existing = _items[index];

      _items[index] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
    } else {
      _items.add(item.copyWith(lineId: 'line-${_nextId++}'));
    }

    notifyListeners();
  }

  // Increase the quantity of a specific cart line.
  void increase(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    final item = _items[index];

    _items[index] = item.copyWith(quantity: item.quantity + 1);

    notifyListeners();
  }

  // Decrease quantity without going below 1.
  void decrease(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    final item = _items[index];

    if (item.quantity <= 1) return;

    _items[index] = item.copyWith(quantity: item.quantity - 1);

    notifyListeners();
  }

  // Remove a specific cart line.
  void remove(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    _items.removeAt(index);

    notifyListeners();
  }

  // Empty the cart.
  void clear() {
    if (_items.isEmpty) return;

    _items.clear();

    notifyListeners();
  }

  int _findIndex(String lineId) {
    return _items.indexWhere((item) => item.lineId == lineId);
  }
}
