import 'package:flutter_test/flutter_test.dart';

import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';
import 'package:projet_ecommerce/state/product_controller.dart';

void main() {
  late ProductController products;
  late CartController cart;
  late String productId;

  setUp(() {
    products = ProductController();

    final produit = products.produits.first;

    productId = produit.id.toString();

    products.updateProduct(produit.id, {'stock': 5});

    cart = CartController(productController: products);
  });

  tearDown(() {
    cart.dispose();
    products.dispose();
  });

  CartItem article({int quantity = 1, String color = 'Noir', String? id}) {
    return CartItem(
      productId: id ?? productId,
      productName: 'T-shirt Classique',
      unitPrice: 99,
      category: 'T-shirts',
      size: 'M',
      color: color,
      quantity: quantity,
    );
  }

  test('Adding products within available stock works', () {
    cart.add(article(quantity: 3));

    expect(cart.unitCount, 3);
    expect(cart.total, 297);
  });

  test('Cannot add more than available stock', () {
    expect(() => cart.add(article(quantity: 6)), throwsArgumentError);

    expect(cart.isEmpty, true);
  });

  test('Repeated additions cannot exceed stock', () {
    cart.add(article(quantity: 4));

    expect(() => cart.add(article(quantity: 2)), throwsArgumentError);

    expect(cart.unitCount, 4);
  });

  test('Different configurations share the same stock', () {
    cart.add(article(quantity: 3, color: 'Noir'));

    expect(
      () => cart.add(article(quantity: 3, color: 'Lavande')),
      throwsArgumentError,
    );

    expect(cart.unitCount, 3);
  });

  test('Quantity can increase within stock limit', () {
    cart.add(article(quantity: 4));

    cart.increase(cart.items.first.lineId);

    expect(cart.unitCount, 5);
  });

  test('Quantity cannot increase beyond stock limit', () {
    cart.add(article(quantity: 5));

    expect(() => cart.increase(cart.items.first.lineId), throwsArgumentError);

    expect(cart.unitCount, 5);
  });

  test('Decreasing quantity allows another addition', () {
    cart.add(article(quantity: 5));

    cart.decrease(cart.items.first.lineId);

    cart.add(article());

    expect(cart.unitCount, 5);
  });

  test('Deleted products cannot be added or increased', () {
    cart.add(article());

    products.deleteProduct(int.parse(productId));

    expect(() => cart.add(article()), throwsArgumentError);

    expect(() => cart.increase(cart.items.first.lineId), throwsArgumentError);

    expect(cart.unitCount, 1);
  });

  test('Unavailable products cannot be added', () {
    products.updateProduct(int.parse(productId), {'disponible': false});

    expect(() => cart.add(article()), throwsArgumentError);

    expect(cart.isEmpty, true);
  });
}
