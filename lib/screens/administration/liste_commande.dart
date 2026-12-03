import 'package:flutter/material.dart';
import 'detail_commande.dart';
import 'form_product.dart' show aubergine;

class ListeCommandes extends StatefulWidget {
  const ListeCommandes({super.key});

  @override
  State<ListeCommandes> createState() => _ListeCommandesState();
}

class _ListeCommandesState extends State<ListeCommandes> {
  // Filtre d'affichage : "Toutes" + les statuts
  static final List<String> _filtres = ['Toutes', ...statutsCommande];
  String _filtre = 'Toutes';

  // TODO: remplacer par la vraie source de données (à décider avec l'équipe).
  // Pour l'instant : quelques commandes de test gardées en mémoire.
  // Chaque commande garde la configuration choisie par le client
  // (taille, couleur, texte, image).
  final List<Map<String, dynamic>> _commandes = [
    {
      'id': 'CMD-001',
      'client': 'Sara Benali',
      'telephone': '0612345678',
      'adresse': 'Rue des Orangers, Agadir',
      'date': DateTime(2026, 11, 27),
      'produit': 'T-shirt Oversize',
      'taille': 'M',
      'couleur': 'Rose poudré',
      'texte': 'Sara',
      'image': null,
      'prix': 99.0,
      'quantite': 1,
      'statut': 'En attente',
    },
    {
      'id': 'CMD-002',
      'client': 'Youssef El Amrani',
      'telephone': '0698765432',
      'adresse': 'Av. Hassan II, Casablanca',
      'date': DateTime(2026, 11, 26),
      'produit': 'Mug Lavande',
      'taille': null,
      'couleur': null,
      'texte': 'Meilleur papa',
      'image': null,
      'prix': 49.0,
      'quantite': 2,
      'statut': 'En préparation',
    },
    {
      'id': 'CMD-003',
      'client': 'Khadija Idrissi',
      'telephone': '0655443322',
      'adresse': 'Quartier Agdal, Rabat',
      'date': DateTime(2026, 11, 24),
      'produit': 'Sac Noir',
      'taille': null,
      'couleur': null,
      'texte': null,
      'image': null,
      'prix': 149.0,
      'quantite': 1,
      'statut': 'Livrée',
    },
  ];

  List<Map<String, dynamic>> get _visibles {
    final liste = _commandes
        .where((c) => _filtre == 'Toutes' || c['statut'] == _filtre)
        .toList();
    // Les plus récentes d'abord
    liste.sort(
        (a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    return liste;
  }

  int _compte(String filtre) => filtre == 'Toutes'
      ? _commandes.length
      : _commandes.where((c) => c['statut'] == filtre).length;

  Future<void> _ouvrir(Map<String, dynamic> commande) async {
    final maj = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => DetailCommande(commande: commande)),
    );
    if (maj == null || !mounted) return;
    setState(() {
      final i = _commandes.indexOf(commande);
      if (i >= 0) _commandes[i] = maj;
    });
  }

  Widget _carte(Map<String, dynamic> c) {
    const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    const gris = TextStyle(color: Colors.grey);

    final statut = c['statut'] as String;
    final total = (c['prix'] as num) * (c['quantite'] as int);
    final details = [
      c['produit'],
      if (c['taille'] != null) c['taille'],
      if (c['couleur'] != null) c['couleur'],
      if ((c['quantite'] as int) > 1) 'x${c['quantite']}',
    ].join(' • ');

    return InkWell(
      onTap: () => _ouvrir(c),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${c['id']} • ${c['client']}',
                    style: gras,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(details, style: gris),
                  const SizedBox(height: 2),
                  Text(formaterDate(c['date'] as DateTime), style: gris),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${total.toStringAsFixed(2)} MAD',
                  style: gras.copyWith(color: aubergine),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: couleurStatut(statut).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      color: couleurStatut(statut),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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
      appBar: AppBar(title: const Text('Commandes')),
      body: Column(
        children: [
          // Filtre par statut (avec le nombre de commandes)
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _filtres
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$f (${_compte(f)})'),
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
                ? const Center(child: Text('Aucune commande'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: liste.length,
                    itemBuilder: (context, i) => _carte(liste[i]),
                  ),
          ),
        ],
      ),
    );
  }
}