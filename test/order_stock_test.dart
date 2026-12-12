import 'package:flutter_test/flutter_test.dart';

import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/produit.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/product_controller.dart';
import 'package:projet_ecommerce/state/order_controller.dart';

void main() {
  late ProductController products;
  late OrderController orders;
  late Produit productA;
  late Produit productB;

  setUp(() {
    products = ProductController();

    productA = products.produits[0];
    productB = products.produits[1];

    products.updateProduct(productA.id, {'stock': 5});

    products.updateProduct(productB.id, {'stock': 10});

    orders = OrderController(productController: products);
  });

  tearDown(() {
    orders.dispose();
    products.dispose();
  });

  int stock(Produit produit) {
    return products.getProductById(produit.id)!.stock;
  }

  CartItem article(Produit produit, {int quantity = 1, String? text}) {
    return CartItem(
      productId: produit.id.toString(),
      productName: produit.nom,
      category: produit.categorie,
      unitPrice: produit.prix,
      color: produit.availableColors.isEmpty
          ? null
          : produit.availableColors.first,
      size: produit.tailles.isEmpty ? null : produit.tailles.first,
      quantity: quantity,
      printText: text,
    );
  }

  ShopOrder placeOrder(List<CartItem> items) {
    return orders.placeOrder(
      userId: 'USER-2',
      client: 'Client Test',
      telephone: '0600000000',
      adresse: 'Agadir',
      items: items,
    );
  }

  test('Successful order deducts stock', () {
    placeOrder([article(productA, quantity: 2)]);

    expect(stock(productA), 3);
    expect(orders.totalOrders, 1);
  });

  test('Multiple products have stock deducted', () {
    placeOrder([
      article(productA, quantity: 2),
      article(productB, quantity: 4),
    ]);

    expect(stock(productA), 3);
    expect(stock(productB), 6);
  });

  test('Personalized configurations share stock', () {
    placeOrder([
      article(productA, quantity: 2, text: 'Hello'),
      article(productA, quantity: 3, text: 'Memories'),
    ]);

    expect(stock(productA), 0);
    expect(orders.totalOrders, 1);
  });

  test('Combined quantity cannot exceed stock', () {
    expect(
      () => placeOrder([
        article(productA, quantity: 3, text: 'Hello'),
        article(productA, quantity: 3, text: 'Memories'),
      ]),
      throwsArgumentError,
    );

    expect(stock(productA), 5);
    expect(orders.isEmpty, true);
  });

  test('Failed order never partially deducts stock', () {
    expect(
      () => placeOrder([
        article(productA, quantity: 2),
        article(productB, quantity: 11),
      ]),
      throwsArgumentError,
    );

    expect(stock(productA), 5);
    expect(stock(productB), 10);
    expect(orders.isEmpty, true);
  });

  test('Product becomes unavailable at zero stock', () {
    placeOrder([article(productA, quantity: 5)]);

    final updated = products.getProductById(productA.id)!;

    expect(updated.stock, 0);
    expect(updated.isAvailable, false);

    expect(products.produitsDisponibles.any((p) => p.id == productA.id), false);
  });

  test('Deleted product prevents order creation', () {
    final item = article(productA);

    products.deleteProduct(productA.id);

    expect(() => placeOrder([item]), throwsArgumentError);

    expect(orders.isEmpty, true);
  });

  test('Unavailable product prevents order creation', () {
    products.updateProduct(productA.id, {'disponible': false});

    expect(() => placeOrder([article(productA)]), throwsArgumentError);

    expect(stock(productA), 5);
    expect(orders.isEmpty, true);
  });

  test('Modified price prevents outdated checkout', () {
    final item = article(productA);

    products.updateProduct(productA.id, {'prix': productA.prix + 20});

    expect(() => placeOrder([item]), throwsArgumentError);

    expect(stock(productA), 5);
    expect(orders.isEmpty, true);
  });

  test('Product listeners are notified after deduction', () {
    int notifications = 0;

    products.addListener(() {
      notifications++;
    });

    placeOrder([article(productA), article(productB)]);

    expect(notifications, 1);
    expect(stock(productA), 4);
    expect(stock(productB), 9);
  });
}
