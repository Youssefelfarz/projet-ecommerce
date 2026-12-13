import 'package:flutter/material.dart';

import 'dart:typed_data';
import 'package:projet_ecommerce/services/api_client.dart';
import 'add_product.dart';
import 'update_product.dart';
import 'form_product.dart' show aubergine, couleursProduit;

import 'package:projet_ecommerce/state/product_controller.dart';

class ListeProduits extends StatefulWidget {
  const ListeProduits({super.key});

  @override
  State<ListeProduits> createState() => _ListeProduitsState();
}

class _ListeProduitsState extends State<ListeProduits> {
  final ProductController _controller = ProductController.instance;

  static const List<String> _filtres = ['Tout', 'T-shirts', 'Mugs', 'Sacs'];

  String _filtre = 'Tout';

  List<Map<String, dynamic>> get _visibles {
    return _controller
        .filterProducts(categorie: _filtre)
        .map((produit) => produit.toMap())
        .toList();
  }

  void _afficherErreur(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _ajouter() async {
    final data = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddProduct()),
    );

    if (data == null || !mounted) return;

    try {
      await _controller.addProductRemote(data);
    } on ApiException catch (error) {
      if (!mounted) return;
      _afficherErreur(error.message);
    }
  }

  Future<void> _modifier(Map<String, dynamic> produit) async {
    final data = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => UpdateProduct(produit: produit)),
    );

    if (data == null || !mounted) return;

        try {
      await _controller.updateProductRemote(produit['id'] as int, data);
    } on ApiException catch (error) {
      if (!mounted) return;
      _afficherErreur(error.message);
    }
  }

    Future<void> _supprimer(Map<String, dynamic> produit) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text('« ${produit['nom']} » sera supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) return;

    try {
      await _controller.deleteProductRemote(produit['id'] as int);
    } on ApiException catch (error) {
      if (!mounted) return;
      _afficherErreur(error.message);
    }
  }

  Widget _photo(Map<String, dynamic> p) {
    const icone = Icon(Icons.image_outlined, color: aubergine);

    final bytes = p['image'] as Uint8List?;
    final asset = p['imageAsset'] as String?;

    Widget assetImage() {
      if (asset == null || asset.isEmpty) {
        return icone;
      }

      return Image.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => icone,
      );
    }

    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => assetImage(),
      );
    }

    return assetImage();
  }

  Widget _carte(Map<String, dynamic> p) {
    const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);

    const gris = TextStyle(color: Colors.grey);

    final tailles = List<String>.from(p['tailles'] ?? []);

    final estMug = p['categorie'] == 'Mugs';

    final dispo = p['disponible'] == true && (p['stock'] as int) > 0;

    final prix = (p['prix'] as num?)?.toDouble() ?? 0;

    final couleurs = List<String>.from(p['couleurs'] ?? []);

    final unique = p['couleur'] as String?;

    final pastilles = couleurs.isNotEmpty
        ? couleurs
        : (unique != null ? [unique] : <String>[]);

    return InkWell(
      onTap: () => _modifier(p),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80,
              height: 80,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: aubergine.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _photo(p),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['nom'] ?? '',
                    style: gras,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 2),

                  Text(
                    '${prix.toStringAsFixed(2)} MAD',
                    style: gras.copyWith(color: aubergine),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '${estMug ? 'Matière' : 'Tissu'} : '
                    '${p['matiere'] ?? '-'}',
                    style: gris,
                  ),

                  if (tailles.isNotEmpty)
                    Text('Tailles : ${tailles.join(', ')}', style: gris),

                  if (pastilles.isNotEmpty) ...[
                    const SizedBox(height: 4),

                    Wrap(
                      spacing: 6,
                      children: pastilles.map((c) {
                        return Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: couleursProduit[c],
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 4),

                  Text(
                    dispo ? 'Disponible • stock ${p['stock']}' : 'Indisponible',
                    style: TextStyle(
                      color: dispo ? Colors.green[700] : Colors.red[700],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Delete button.
            IconButton(
              onPressed: () => _supprimer(p),
              icon: const Icon(Icons.delete_outline),
              color: aubergine,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produits')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouter,
        backgroundColor: aubergine,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),

      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          final liste = _visibles;

          return Column(
            children: [
              // Category filter.
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: _filtres.map((f) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filtre == f,
                        selectedColor: aubergine.withValues(alpha: 0.2),
                        onSelected: (_) {
                          setState(() => _filtre = f);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              Expanded(
                child: liste.isEmpty
                    ? const Center(child: Text('Aucun produit'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: liste.length,
                        itemBuilder: (context, i) {
                          return _carte(liste[i]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
