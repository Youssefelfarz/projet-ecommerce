import 'package:flutter_test/flutter_test.dart';

import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/order_controller.dart';
import 'package:projet_ecommerce/state/auth_controller.dart';

void main() {
  late OrderController orders;
  late AuthController auth;

  const article = CartItem(
    productId: '1',
    productName: 'T-shirt Classique',
    unitPrice: 99,
    quantity: 2,
    color: 'Noir',
    size: 'M',
  );

  setUp(() {
    orders = OrderController();
    auth = AuthController();
  });

  tearDown(() {
    orders.dispose();
    auth.dispose();
  });

  ShopOrder createOrder(String? userId) {
    return orders.placeOrder(
      userId: userId,
      client: 'Client Test',
      telephone: '0600000000',
      adresse: 'Agadir',
      items: const [article],
    );
  }

  test('Order stores customer ID', () {
    final order = createOrder('USER-2');

    expect(order.userId, 'USER-2');
    expect(order.toMap()['userId'], 'USER-2');
  });

  test('Customers have separate order histories', () {
    final orderA = createOrder('USER-2');
    final orderB = createOrder('USER-3');

    final historyA = orders.ordersByUser('USER-2');
    final historyB = orders.ordersByUser('USER-3');

    expect(historyA.length, 1);
    expect(historyA.first.id, orderA.id);

    expect(historyB.length, 1);
    expect(historyB.first.id, orderB.id);
  });

  test('Customer can have multiple orders', () {
    createOrder('USER-2');
    createOrder('USER-3');
    createOrder('USER-2');

    expect(orders.ordersByUser('USER-2').length, 2);
  });

  test('Unknown customer has empty order history', () {
    createOrder('USER-2');

    expect(orders.ordersByUser('UNKNOWN'), isEmpty);
  });

  test('Administrator order list includes all customers', () {
    createOrder('USER-2');
    createOrder('USER-3');

    expect(orders.totalOrders, 2);
    expect(orders.orders.length, 2);
  });

  test('Status modification preserves order ownership', () {
    final order = createOrder('USER-2');

    orders.updateStatus(order.id, OrderStatus.delivered);

    final updated = orders.ordersByUser('USER-2').first;

    expect(updated.userId, 'USER-2');
    expect(updated.statut, OrderStatus.delivered);
  });

  test('Orders without owner are excluded from customer history', () {
    createOrder(null);
    createOrder('USER-2');

    expect(orders.totalOrders, 2);
    expect(orders.ordersByUser('USER-2').length, 1);
  });

  test('Changing profile email preserves order history', () {
    auth.login(email: 'client@example.com', password: 'Client123');

    final id = auth.currentUser!.id;

    createOrder(id);

    auth.updateProfile(
      nom: 'Updated Customer',
      email: 'updated@example.com',
      telephone: '0600000000',
      adresse: 'Agadir',
    );

    expect(auth.currentUser!.id, id);

    expect(orders.ordersByUser(auth.currentUser!.id).length, 1);
  });

  test('Empty customer ID is rejected', () {
    expect(() => createOrder(''), throwsArgumentError);
  });

  test('Switching accounts returns different order histories', () {
    auth.login(email: 'client@example.com', password: 'Client123');

    createOrder(auth.currentUser!.id);

    auth.logout();

    auth.register(
      nom: 'Second Customer',
      email: 'second@example.com',
      password: 'Second123',
    );

    auth.login(email: 'second@example.com', password: 'Second123');

    expect(orders.ordersByUser(auth.currentUser!.id), isEmpty);

    createOrder(auth.currentUser!.id);

    expect(orders.ordersByUser(auth.currentUser!.id).length, 1);

    expect(orders.totalOrders, 2);
  });
}
