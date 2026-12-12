import 'package:flutter_test/flutter_test.dart';
import 'package:projet_ecommerce/state/product_controller.dart';

void main() {
  late ProductController controller;

  setUp(() {
    controller = ProductController();
  });

  tearDown(() {
    controller.dispose();
  });

  Map<String, dynamic> testProduct() {
    return {
      'nom': 'Mug Test',
      'categorie': 'Mugs',
      'description': 'Produit personnalisé',
      'prix': 59.50,
      'stock': 10,
      'disponible': true,
      'couleur': 'Noir',
      'matiere': 'Verre',
      'couleurs': <String>[],
      'tailles': <String>[],
      'image': null,
      'imageAsset': 'assets/images/produits/Mug_Noir.webp',
    };
  }

  test('Initial catalogue contains 20 products', () {
    expect(controller.totalProduits, 20);
    expect(controller.totalDisponibles, 20);
  });

  test('All product IDs are unique', () {
    final ids = controller.produits.map((p) => p.id).toSet();

    expect(ids.length, 20);
  });

  test('Filter products by category', () {
    expect(controller.filterProducts(categorie: 'T-shirts').length, 4);

    expect(controller.filterProducts(categorie: 'Mugs').length, 8);

    expect(controller.filterProducts(categorie: 'Sacs').length, 8);
  });

  test('Preserve initial product prices', () {
    final tshirt = controller.produits.firstWhere(
      (p) => p.nom == 'T-shirt Oversize',
    );

    final mug = controller.produits.firstWhere((p) => p.nom == 'Mug Lavande');

    final sac = controller.produits.firstWhere((p) => p.nom == 'Sac Noir');

    expect(tshirt.prix, 119.0);
    expect(mug.prix, 49.0);
    expect(sac.prix, 149.0);
  });

  test('Search ignores capitalization', () {
    final results = controller.filterProducts(
      categorie: 'Mugs',
      recherche: 'LAVANDE',
    );

    expect(results.length, 1);
    expect(results.first.nom, 'Mug Lavande');
  });

  test('Preserve product configurations', () {
    final tshirt = controller.produits.first;
    final mug = controller.filterProducts(categorie: 'Mugs').first;

    expect(tshirt.tailles.length, 4);
    expect(tshirt.availableColors.length, 4);

    expect(mug.tailles, isEmpty);
    expect(mug.availableColors.length, 1);
  });

  test('Add a product with a decimal price', () {
    final produit = controller.addProduct(testProduct());

    expect(controller.totalProduits, 21);
    expect(produit.prix, 59.50);
    expect(produit.id, 21);
  });

  test('Update product without changing its ID', () {
    final produit = controller.addProduct(testProduct());

    controller.updateProduct(produit.id, {'prix': 69.90, 'stock': 5});

    final updated = controller.getProductById(produit.id)!;

    expect(updated.id, produit.id);
    expect(updated.prix, 69.90);
    expect(updated.stock, 5);
    expect(updated.nom, 'Mug Test');
    expect(updated.image, produit.image);
  });

  test('Delete a product', () {
    final produit = controller.addProduct(testProduct());

    expect(controller.deleteProduct(produit.id), true);

    expect(controller.totalProduits, 20);

    expect(controller.getProductById(produit.id), isNull);
  });

  test('Exclude unavailable products from catalogue', () {
    final produit = controller.addProduct(testProduct());

    controller.updateProduct(produit.id, {'disponible': false});

    expect(controller.totalProduits, 21);
    expect(controller.totalDisponibles, 20);
  });

  test('Exclude out-of-stock products', () {
    final produit = controller.addProduct(testProduct());

    controller.updateProduct(produit.id, {'stock': 0});

    expect(controller.totalDisponibles, 20);
  });

  test('Reject negative prices', () {
    final data = testProduct();
    data['prix'] = -10;

    expect(() => controller.addProduct(data), throwsArgumentError);
  });

  test('Notify screens when a product is added', () {
    int notifications = 0;

    controller.addListener(() {
      notifications++;
    });

    controller.addProduct(testProduct());

    expect(notifications, 1);
  });
}
