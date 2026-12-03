import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'add_product.dart';
import 'update_product.dart';
import 'form_product.dart' show aubergine, couleursProduit, nomCategorie;

const String _dossierImages = 'assets/images/produits/';

Map<String, dynamic> _tshirt(String coupe, String fichier, double prix) => {
      'nom': 'T-shirt $coupe',
      'prix': prix,
      'stock': 30,
      'description': '',
      'categorie': 'T-shirts',
      'coupe': coupe,
      'couleur': null,
      'couleurs': <String>['Noir', 'Lavande', 'Vert sauge', 'Rose poudré'],
      'matiere': 'Coton',
      'tailles': <String>['S', 'M', 'L', 'XL'],
      'disponible': true,
      'image': null,
      'imageAsset': '$_dossierImages$fichier',
    };

// Mug ou Sac : un produit par couleur (nom = catégorie + couleur)
Map<String, dynamic> _accessoire(String categorie, String couleur,
        String fichier, double prix, String matiere) =>
    {
      'nom': '${nomCategorie[categorie]} $couleur',
      'prix': prix,
      'stock': 20,
      'description': '',
      'categorie': categorie,
      'coupe': null,
      'couleur': couleur,
      'couleurs': <String>[],
      'matiere': matiere,
      'tailles': <String>[],
      'disponible': true,
      'image': null,
      'imageAsset': '$_dossierImages$fichier',
    };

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
    final List<Map<String, dynamic>> _produits = [
    // T-shirts (un par coupe)
    _tshirt('Classique', 'T-shirt_classique.png', 99),
    _tshirt('Oversize', 'T-shirt_oversize.png', 119),
    _tshirt('Manches longues', 'T-shirt_manches_longues.png', 129),
    _tshirt('Ajusté', 'T-shirt_ajuste.png', 99),

    _accessoire('Mugs', 'Noir', 'Mug_Noir.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Marron chocolat', 'Mug_Marron_chocolat.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Bleu marine', 'Mug_Bleu_marine.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Vert sapin', 'Mug_Vert_sapin.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Rose poudré', 'Mug_Rose_poudre.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Lavande', 'Mug_Lavande.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Bleu ciel', 'Mug_Bleu_ciel.webp', 49, 'Verre'),
    _accessoire('Mugs', 'Vert sauge', 'Mug_Vert_sauge.webp', 49, 'Verre'),

    _accessoire('Sacs', 'Noir', 'Sac_Noir.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Marron chocolat', 'Sac_Marron_chocolat.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Bleu marine', 'Sac_Bleu_marine.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Vert sapin', 'Sac_Vert_sapin.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Rose poudré', 'Sac_Rose_poudre.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Lavande', 'Sac_Lavande.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Bleu ciel', 'Sac_Bleu_ciel.webp', 149, 'Toile'),
    _accessoire('Sacs', 'Vert sauge', 'Sac_Vert_sauge.webp', 149, 'Toile'),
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

  // Photo du produit : photo choisie > image du dossier assets > icône
  Widget _photo(Map<String, dynamic> p) {
    const icone = Icon(Icons.image_outlined, color: aubergine);
    final bytes = p['image'] as Uint8List?;
    final asset = p['imageAsset'] as String?;

    if (bytes != null) return Image.memory(bytes, fit: BoxFit.cover);
    if (asset != null) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => icone,
      );
    }
    return icone;
  }

  Widget _carte(Map<String, dynamic> p) {
    const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    const gris = TextStyle(color: Colors.grey);

    final tailles = List<String>.from(p['tailles'] ?? []);
    final estMug = p['categorie'] == 'Mugs';
    final dispo = p['disponible'] == true;
    final prix = (p['prix'] as num?)?.toDouble() ?? 0;

    // T-shirts : plusieurs couleurs au choix du client ; Mugs/Sacs : une seule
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
              child: _photo(p),
            ),
            const SizedBox(width: 12),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom : T-shirt Oversize, Mug Lavande, Sac Noir...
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
                  if (pastilles.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: pastilles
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