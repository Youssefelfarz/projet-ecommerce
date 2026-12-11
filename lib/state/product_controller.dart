import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/produit.dart';
import 'package:projet_ecommerce/data/product_catalogue.dart';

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

  // Shared instance for the whole application.
  static final ProductController instance = ProductController();

  late final List<Produit> _produits;
  late int _nextId;

  static const List<String> categories = ['T-shirts', 'Mugs', 'Sacs'];

  // ---------------------------------------
  // READ PRODUCTS
  // ---------------------------------------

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

  // ---------------------------------------
  // FILTER AND SEARCH
  // ---------------------------------------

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

  // ---------------------------------------
  // ADD PRODUCT
  // ---------------------------------------

  Produit addProduct(Map<String, dynamic> data) {
    final produit = Produit.fromMap(data, id: _nextId);

    _validateProduct(produit);

    _nextId++;
    _produits.add(produit);

    notifyListeners();

    return produit;
  }

  // ---------------------------------------
  // UPDATE PRODUCT
  // ---------------------------------------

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

  // ---------------------------------------
  // DELETE PRODUCT
  // ---------------------------------------

  bool deleteProduct(int id) {
    final index = _produits.indexWhere((produit) => produit.id == id);

    if (index == -1) {
      return false;
    }

    _produits.removeAt(index);

    notifyListeners();

    return true;
  }

  // ---------------------------------------
  // VALIDATION
  // ---------------------------------------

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
