import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/state/product_controller.dart';

class CartController extends ChangeNotifier {
  CartController({ProductController? productController})
    : _products = productController;

  static final CartController instance = CartController(
    productController: ProductController.instance,
  );

  final ProductController? _products;

  final List<CartItem> _items = [];

  int _nextId = 1;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  double get total => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get unitCount => _items.fold(0, (sum, item) => sum + item.quantity);

  int quantityForProduct(String productId) {
    return _items
        .where((item) => item.productId == productId)
        .fold(0, (sum, item) => sum + item.quantity);
  }

  void _validateStock(String productId, int additionalQuantity) {
    final products = _products;

    if (products == null) return;

    final id = int.tryParse(productId);

    final produit = id == null ? null : products.getProductById(id);

    if (produit == null || !produit.isAvailable) {
      throw ArgumentError('Ce produit est indisponible.');
    }

    final requestedQuantity =
        quantityForProduct(productId) + additionalQuantity;

    if (requestedQuantity > produit.stock) {
      throw ArgumentError('Stock insuffisant pour ${produit.nom}.');
    }
  }

  void add(CartItem item) {
    if (item.quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero');
    }

    if (!item.unitPrice.isFinite || item.unitPrice < 0) {
      throw ArgumentError('Invalid unit price');
    }

    _validateStock(item.productId, item.quantity);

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

  void increase(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    final item = _items[index];

    _validateStock(item.productId, 1);

    _items[index] = item.copyWith(quantity: item.quantity + 1);

    notifyListeners();
  }

  void decrease(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    final item = _items[index];

    if (item.quantity <= 1) return;

    _items[index] = item.copyWith(quantity: item.quantity - 1);

    notifyListeners();
  }

  void remove(String lineId) {
    final index = _findIndex(lineId);

    if (index == -1) return;

    _items.removeAt(index);

    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;

    _items.clear();

    notifyListeners();
  }

  int _findIndex(String lineId) {
    return _items.indexWhere((item) => item.lineId == lineId);
  }
}
