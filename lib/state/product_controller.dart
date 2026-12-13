import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/produit.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/data/product_catalogue.dart';
import 'package:projet_ecommerce/services/api_client.dart';
import 'package:projet_ecommerce/services/api_mappers.dart';

class ProductController extends ChangeNotifier {
  ProductController() {
    _produits = createInitialCatalogue();

    _nextId =
        _produits.fold<int>(
          0,
          (maxId, produit) => produit.id > maxId ? produit.id : maxId,
        ) +
        1;
  }

  static final ProductController instance = ProductController();

  late final List<Produit> _produits;
  late int _nextId;

  static const List<String> categories = ['T-shirts', 'Mugs', 'Sacs'];

  List<Produit> get produits => List<Produit>.unmodifiable(_produits);

  int get totalProduits => _produits.length;

  List<Produit> get produitsDisponibles =>
      List<Produit>.unmodifiable(_produits.where((p) => p.isAvailable));

  int get totalDisponibles => produitsDisponibles.length;

  int get totalIndisponibles => totalProduits - totalDisponibles;

  Produit? getProductById(int id) {
    for (final produit in _produits) {
      if (produit.id == id) {
        return produit;
      }
    }

    return null;
  }

  List<Produit> filterProducts({
    String categorie = 'Tout',
    String recherche = '',
    bool availableOnly = false,
  }) {
    final query = recherche.trim().toLowerCase();

    return List<Produit>.unmodifiable(
      _produits.where((produit) {
        final matchesCategory =
            categorie == 'Tout' || produit.categorie == categorie;

        final searchableText = [
          produit.nom,
          produit.description,
          produit.categorie,
          produit.matiere ?? '',
          produit.coupe ?? '',
          ...produit.availableColors,
        ].join(' ').toLowerCase();

        final matchesSearch = query.isEmpty || searchableText.contains(query);

        final matchesAvailability = !availableOnly || produit.isAvailable;

        return matchesCategory && matchesSearch && matchesAvailability;
      }),
    );
  }

  Future<void> loadFromServer() async {
    final data = await ApiClient.instance.get('/api/produits');

    final lignes = (data['produits'] as List).cast<Map<String, dynamic>>();
    final charges = await Future.wait(lignes.map(produitFromJson));

    _produits
      ..clear()
      ..addAll(charges);

    notifyListeners();
  }

  Future<Map<String, dynamic>> _bodyFromForm(Map<String, dynamic> data) async {
    String? imageAsset = data['imageAsset'] as String?;
    final bytes = data['image'] as Uint8List?;

    if (bytes != null) {
      imageAsset = await ApiClient.instance.uploadImage(
        '/api/uploads/produit',
        bytes,
      );
    }

    return {
      'nom': data['nom'],
      'categorie': data['categorie'],
      'description': data['description'],
      'prix': data['prix'],
      'stock': data['stock'],
      'disponible': data['disponible'],
      'matiere': data['matiere'],
      'coupe': data['coupe'],
      'couleur': data['couleur'],
      'couleurs': data['couleurs'],
      'tailles': data['tailles'],
      'imageAsset': imageAsset,
    };
  }

  Future<void> addProductRemote(Map<String, dynamic> data) async {
    final body = await _bodyFromForm(data);

    await ApiClient.instance.post('/api/admin/produits', body: body);

    await loadFromServer();
  }

  Future<void> updateProductRemote(int id, Map<String, dynamic> data) async {
    final body = await _bodyFromForm(data);

    await ApiClient.instance.put('/api/admin/produits/$id', body: body);

    await loadFromServer();
  }

  Future<void> deleteProductRemote(int id) async {
    await ApiClient.instance.delete('/api/admin/produits/$id');

    await loadFromServer();
  }

  Produit addProduct(Map<String, dynamic> data) {
    final produit = Produit.fromMap(data, id: _nextId);

    _validateProduct(produit);

    _nextId++;
    _produits.add(produit);

    notifyListeners();

    return produit;
  }

  bool updateProduct(int id, Map<String, dynamic> data) {
    final index = _produits.indexWhere((produit) => produit.id == id);

    if (index == -1) {
      return false;
    }

    final updatedData = {..._produits[index].toMap(), ...data};

    final updated = Produit.fromMap(updatedData, id: id);

    _validateProduct(updated);

    _produits[index] = updated;

    notifyListeners();

    return true;
  }

  bool deleteProduct(int id) {
    final index = _produits.indexWhere((produit) => produit.id == id);

    if (index == -1) {
      return false;
    }

    _produits.removeAt(index);

    notifyListeners();

    return true;
  }

  Map<int, int> _groupQuantities(List<CartItem> items) {
    final quantities = <int, int>{};

    for (final item in items) {
      final id = int.tryParse(item.productId);

      if (id == null || item.quantity <= 0) {
        throw ArgumentError('Article du panier invalide.');
      }

      quantities[id] = (quantities[id] ?? 0) + item.quantity;
    }

    return quantities;
  }

  void validateStock(List<CartItem> items) {
    final quantities = _groupQuantities(items);

    for (final entry in quantities.entries) {
      final produit = getProductById(entry.key);

      if (produit == null) {
        throw ArgumentError("Un produit du panier n'existe plus.");
      }

      if (!produit.isAvailable) {
        throw ArgumentError('${produit.nom} est indisponible.');
      }

      if (entry.value > produit.stock) {
        throw ArgumentError(
          'Stock insuffisant pour ${produit.nom}. '
          'Stock disponible : ${produit.stock}.',
        );
      }
    }

    for (final item in items) {
      final produit = getProductById(int.parse(item.productId))!;

      if (item.unitPrice != produit.prix) {
        throw ArgumentError(
          'Le prix de ${produit.nom} a changé. '
          'Veuillez actualiser votre panier.',
        );
      }

      if (produit.availableColors.isNotEmpty &&
          !produit.availableColors.contains(item.color)) {
        throw ArgumentError('Couleur indisponible pour ${produit.nom}.');
      }

      if (produit.tailles.isNotEmpty && !produit.tailles.contains(item.size)) {
        throw ArgumentError('Taille indisponible pour ${produit.nom}.');
      }
    }
  }

  void deductStock(List<CartItem> items) {
    validateStock(items);

    final quantities = _groupQuantities(items);

    final updates = <int, Produit>{};

    for (final entry in quantities.entries) {
      final index = _produits.indexWhere((produit) => produit.id == entry.key);

      final produit = _produits[index];

      updates[index] = Produit.fromMap({
        ...produit.toMap(),
        'stock': produit.stock - entry.value,
      }, id: produit.id);
    }

    for (final entry in updates.entries) {
      _produits[entry.key] = entry.value;
    }

    if (updates.isNotEmpty) {
      notifyListeners();
    }
  }

  void restoreStock(List<CartItem> items) {
    final quantities = _groupQuantities(items);

    final updates = <int, Produit>{};

    for (final entry in quantities.entries) {
      final index = _produits.indexWhere((produit) => produit.id == entry.key);

      if (index == -1) continue;

      final produit = _produits[index];

      updates[index] = Produit.fromMap({
        ...produit.toMap(),
        'stock': produit.stock + entry.value,
      }, id: produit.id);
    }

    for (final entry in updates.entries) {
      _produits[entry.key] = entry.value;
    }

    if (updates.isNotEmpty) {
      notifyListeners();
    }
  }

  void _validateProduct(Produit produit) {
    if (produit.nom.trim().isEmpty) {
      throw ArgumentError('Le nom est obligatoire');
    }

    if (!categories.contains(produit.categorie)) {
      throw ArgumentError('Catégorie invalide');
    }

    if (!produit.prix.isFinite || produit.prix <= 0) {
      throw ArgumentError('Prix invalide');
    }

    if (produit.stock < 0) {
      throw ArgumentError('Stock invalide');
    }

    if (produit.categorie == 'T-shirts') {
      if (produit.tailles.isEmpty || produit.couleurs.isEmpty) {
        throw ArgumentError('Les tailles et les couleurs sont obligatoires');
      }
    } else {
      if (produit.couleur == null ||
          produit.couleur!.trim().isEmpty ||
          produit.tailles.isNotEmpty ||
          produit.couleurs.isNotEmpty) {
        throw ArgumentError('Configuration du produit invalide');
      }
    }
  }
}
