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

    products.updateProduct(
      productA.id,
      {'stock': 5},
    );

    products.updateProduct(
      productB.id,
      {'stock': 10},
    );

    orders = OrderController(
      productController: products,
    );
  });

  tearDown(() {
    orders.dispose();
    products.dispose();
  });

  int stock(Produit produit) {
    return products.getProductById(produit.id)!.stock;
  }

  CartItem article(
    Produit produit, {
    int quantity = 1,
    String? text,
  }) {
    return CartItem(
      productId: produit.id.toString(),
      productName: produit.nom,
      category: produit.categorie,
      unitPrice: produit.prix,
      color: produit.availableColors.isEmpty
          ? null
          : produit.availableColors.first,
      size: produit.tailles.isEmpty
          ? null
          : produit.tailles.first,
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

  test('Cancellation restores stock', () {
    final order = placeOrder([
      article(productA, quantity: 3),
    ]);

    expect(stock(productA), 2);

    expect(
      orders.updateStatus(
        order.id,
        OrderStatus.cancelled,
      ),
      true,
    );

    expect(stock(productA), 5);
    expect(orders.cancelledOrders, 1);
  });

  test('Repeated cancellation does not restore stock twice', () {
    final order = placeOrder([
      article(productA, quantity: 2),
    ]);

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(stock(productA), 5);
  });

  test('Cancelled order cannot be reactivated', () {
    final order = placeOrder([
      article(productA, quantity: 2),
    ]);

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(
      orders.updateStatus(
        order.id,
        OrderStatus.pending,
      ),
      false,
    );

    expect(stock(productA), 5);
    expect(orders.cancelledOrders, 1);
  });

  test('Cancellation restores multiple products', () {
    final order = placeOrder([
      article(productA, quantity: 2),
      article(productB, quantity: 4),
    ]);

    expect(stock(productA), 3);
    expect(stock(productB), 6);

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(stock(productA), 5);
    expect(stock(productB), 10);
  });

  test('Cancellation restores personalized configurations', () {
    final order = placeOrder([
      article(
        productA,
        quantity: 2,
        text: 'Hello',
      ),
      article(
        productA,
        quantity: 3,
        text: 'Memories',
      ),
    ]);

    expect(stock(productA), 0);

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(stock(productA), 5);
  });

  test('Sold out product becomes available after cancellation', () {
    final order = placeOrder([
      article(productA, quantity: 5),
    ]);

    expect(
      products.getProductById(productA.id)!.isAvailable,
      false,
    );

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(
      products.getProductById(productA.id)!.isAvailable,
      true,
    );
  });

  test('Normal status changes do not modify stock', () {
    final order = placeOrder([
      article(productA, quantity: 2),
    ]);

    orders.updateStatus(
      order.id,
      OrderStatus.preparing,
    );

    expect(stock(productA), 3);

    orders.updateStatus(
      order.id,
      OrderStatus.shipped,
    );

    expect(stock(productA), 3);

    orders.updateStatus(
      order.id,
      OrderStatus.delivered,
    );

    expect(stock(productA), 3);
  });

  test('Delivered and shipped orders cannot be cancelled', () {
    final order = placeOrder([
      article(productA, quantity: 2),
    ]);

    orders.updateStatus(
      order.id,
      OrderStatus.shipped,
    );

    expect(
      orders.updateStatus(
        order.id,
        OrderStatus.cancelled,
      ),
      false,
    );

    orders.updateStatus(
      order.id,
      OrderStatus.delivered,
    );

    expect(
      orders.updateStatus(
        order.id,
        OrderStatus.cancelled,
      ),
      false,
    );

    expect(stock(productA), 3);
  });

  test('Deleted products are not recreated after cancellation', () {
    final order = placeOrder([
      article(productA, quantity: 2),
      article(productB, quantity: 3),
    ]);

    products.deleteProduct(productA.id);

    expect(
      orders.updateStatus(
        order.id,
        OrderStatus.cancelled,
      ),
      true,
    );

    expect(
      products.getProductById(productA.id),
      isNull,
    );

    expect(stock(productB), 10);
  });

  test('Disabled product remains disabled after restoration', () {
    final order = placeOrder([
      article(productA, quantity: 2),
    ]);

    products.updateProduct(
      productA.id,
      {'disponible': false},
    );

    orders.updateStatus(
      order.id,
      OrderStatus.cancelled,
    );

    expect(stock(productA), 5);

    expect(
      products.getProductById(productA.id)!.isAvailable,
      false,
    );
  });
}