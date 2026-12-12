import 'package:flutter_test/flutter_test.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/order_controller.dart';

void main() {
  late OrderController controller;

  setUp(() {
    controller = OrderController();
  });

  tearDown(() {
    controller.dispose();
  });

  ShopOrder createOrder() {
    return controller.placeOrder(
      client: 'Client Test',
      telephone: '0612345678',
      adresse: 'Agadir',
      items: const [
        CartItem(
          productId: 'test-tshirt',
          productName: 'T-shirt Classique',
          category: 'T-shirts',
          unitPrice: 99,
          quantity: 2,
          size: 'M',
          color: 'Noir',
          printText: 'Team Boutique',
          imageAsset: 'assets/images/produits/T-shirt_classique.png',
        ),
        CartItem(
          productId: 'test-mug',
          productName: 'Mug Lavande',
          category: 'Mugs',
          unitPrice: 49,
          color: 'Lavande',
          imageAsset: 'assets/images/produits/Mug_Lavande.webp',
        ),
        CartItem(
          productId: 'test-sac',
          productName: 'Sac Noir',
          category: 'Sacs',
          unitPrice: 149,
          color: 'Noir',
          imageAsset: 'assets/images/produits/Sac_Noir.webp',
        ),
      ],
    );
  }

  test('Create a multi-product order', () {
    final order = createOrder();

    expect(controller.totalOrders, 1);
    expect(order.items.length, 3);
    expect(order.unitCount, 4);
    expect(order.total, 396.0);
    expect(order.statut, OrderStatus.pending);
  });

  test('Update the order status', () {
    final order = createOrder();

    final result = controller.updateStatus(order.id, OrderStatus.preparing);

    expect(result, true);
    expect(controller.pendingOrders, 0);
    expect(controller.preparingOrders, 1);
  });

  test('Preserve product information after status update', () {
    final order = createOrder();

    controller.updateStatus(order.id, OrderStatus.shipped);

    final updated = controller.getOrderById(order.id)!;

    expect(updated.total, 396.0);
    expect(updated.items.length, 3);

    expect(
      updated.items.first.imageAsset,
      'assets/images/produits/T-shirt_classique.png',
    );

    expect(updated.items.first.printText, 'Team Boutique');
  });

  test('Filter orders by status', () {
    final first = createOrder();
    createOrder();

    controller.updateStatus(first.id, OrderStatus.delivered);

    expect(controller.ordersByStatus(OrderStatus.delivered).length, 1);

    expect(controller.ordersByStatus(OrderStatus.pending).length, 1);

    expect(controller.ordersByStatus('Toutes').length, 2);
  });

  test('Calculate dashboard statistics', () {
    final first = createOrder();
    createOrder();

    controller.updateStatus(first.id, OrderStatus.delivered);

    expect(controller.totalOrders, 2);
    expect(controller.deliveredOrders, 1);
    expect(controller.activeOrders, 1);
    expect(controller.totalOrderValue, 792.0);
    expect(controller.deliveredOrderValue, 396.0);
    expect(controller.totalOrderedProducts, 8);
  });

  test('Exclude cancelled orders from order value', () {
    final order = createOrder();

    controller.updateStatus(order.id, OrderStatus.cancelled);

    expect(controller.cancelledOrders, 1);
    expect(controller.totalOrders, 1);
    expect(controller.totalOrderValue, 0.0);
    expect(controller.totalOrderedProducts, 0);
  });

  test('Reject an invalid status', () {
    final order = createOrder();

    expect(controller.updateStatus(order.id, 'Invalid'), false);

    expect(controller.pendingOrders, 1);
  });

  test('Reject an empty order', () {
    expect(
      () => controller.placeOrder(
        client: 'Client Test',
        telephone: '0612345678',
        adresse: 'Agadir',
        items: [],
      ),
      throwsArgumentError,
    );
  });

  test('Return the most recent orders first', () {
    createOrder();
    final latest = createOrder();

    expect(controller.recentOrders(limit: 1).first.id, latest.id);
  });

  test('Notify connected screens after an update', () {
    final order = createOrder();
    int notifications = 0;

    controller.addListener(() {
      notifications++;
    });

    controller.updateStatus(order.id, OrderStatus.preparing);

    expect(notifications, 1);
  });
}
