import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'add_product.dart';
import 'update_product.dart';
import 'form_product.dart' show aubergine, couleursProduit;

class ListeProduits extends StatefulWidget {
  const ListeProduits({super.key});

  @override
  State<ListeProduits> createState() => _ListeProduitsState();
}

class _ListeProduitsState extends State<ListeProduits> {
  // Filtre d'affichage ("Tout" n'est pas une vraie catégorie)
  static const List<String> _filtres = ['Tout', 'T-shirts', 'Mugs', 'Sacs'];
  String _filtre = 'Tout';

  // TODO: remplacer par la vraie source de données (à décider avec l'équipe).
  // Pour l'instant : quelques produits de test gardés en mémoire.
  final List<Map<String, dynamic>> _produits = [
    {
      'nom': 'T-shirt Small, Medium, Large',
      'prix': 99.0,
      'stock': 40,
      'description': '',
      'categorie': 'T-shirts',
      'couleurs': <String>['Noir', 'Blanc', 'Rose'],
      'matiere': 'Coton',
      'tailles': <String>['S', 'M', 'L'],
      'disponible': true,
      'image': null,
    },
    {
      'nom': 'Mug',
      'prix': 49.0,
      'stock': 25,
      'description': '',
      'categorie': 'Mugs',
      'couleurs': <String>['Blanc', 'Bleu'],
      'matiere': 'Verre',
      'tailles': <String>[],
      'disponible': true,
      'image': null,
    },
    {
      'nom': 'Sac Medium, Large',
      'prix': 149.0,
      'stock': 0,
      'description': '',
      'categorie': 'Sacs',
      'couleurs': <String>['Beige', 'Noir'],
      'matiere': 'Toile',
      'tailles': <String>['M', 'L'],
      'disponible': false,
      'image': null,
    },
  ];

  List<Map<String, dynamic>> get _visibles => _produits
      .where((p) => _filtre == 'Tout' || p['categorie'] == _filtre)
      .toList();

  Future<void> _ajouter() async {
    final data = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddProduct()),
    );
    if (data == null || !mounted) return;
    setState(() => _produits.add(data));
  }

  Future<void> _modifier(Map<String, dynamic> produit) async {
    final data = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => UpdateProduct(produit: produit)),
    );
    if (data == null || !mounted) return;
    setState(() {
      final i = _produits.indexOf(produit);
      if (i >= 0) _produits[i] = data;
    });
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
    setState(() => _produits.remove(produit));
  }

  Widget _carte(Map<String, dynamic> p) {
    const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    const gris = TextStyle(color: Colors.grey);

    final image = p['image'] as Uint8List?;
    final tailles = List<String>.from(p['tailles'] ?? []);
    final couleurs = List<String>.from(p['couleurs'] ?? []);
    final estMug = p['categorie'] == 'Mugs';
    final dispo = p['disponible'] == true;
    final prix = (p['prix'] as num?)?.toDouble() ?? 0;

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
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Container(
              width: 80,
              height: 80,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: aubergine.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: image == null
                  ? const Icon(Icons.image_outlined, color: aubergine)
                  : Image.memory(image, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom complet = catégorie + tailles (ex : T-shirt S-M-L)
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
                  // Mug : matière (plastique / verre) ; sinon : type de tissu
                  Text(
                    '${estMug ? 'Matière' : 'Tissu'} : ${p['matiere'] ?? '-'}',
                    style: gris,
                  ),
                  if (tailles.isNotEmpty)
                    Text('Tailles : ${tailles.join(', ')}', style: gris),
                  // Couleurs au choix du client
                  if (couleurs.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: couleurs
                          .map((c) => Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: couleursProduit[c],
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.grey),
                                ),
                              ))
                          .toList(),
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

            // Supprimer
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
    final liste = _visibles;

    return Scaffold(
      appBar: AppBar(title: const Text('Produits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouter,
        backgroundColor: aubergine,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          // Filtre par catégorie
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _filtres
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: _filtre == f,
                          selectedColor: aubergine.withValues(alpha: 0.2),
                          onSelected: (_) => setState(() => _filtre = f),
                        ),
                      ))
                  .toList(),
            ),
          ),

          Expanded(
            child: liste.isEmpty
                ? const Center(child: Text('Aucun produit'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: liste.length,
                    itemBuilder: (context, i) => _carte(liste[i]),
                  ),
          ),
        ],
      ),
    );
  }
}