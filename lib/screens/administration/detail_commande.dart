import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'form_product.dart' show aubergine, couleursProduit;

// Statuts possibles d'une commande, dans l'ordre du parcours
const List<String> statutsCommande = [
  'En attente',
  'En préparation',
  'Expédiée',
  'Livrée',
  'Annulée',
];

Color couleurStatut(String statut) {
  switch (statut) {
    case 'En attente':
      return Colors.orange.shade800;
    case 'En préparation':
      return Colors.blue.shade700;
    case 'Expédiée':
      return Colors.purple.shade600;
    case 'Livrée':
      return Colors.green.shade700;
    case 'Annulée':
      return Colors.red.shade700;
    default:
      return Colors.grey;
  }
}

String formaterDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

class DetailCommande extends StatefulWidget {
  final Map<String, dynamic> commande;
  const DetailCommande({super.key, required this.commande});

  @override
  State<DetailCommande> createState() => _DetailCommandeState();
}

class _DetailCommandeState extends State<DetailCommande> {
  late String _statut;

  @override
  void initState() {
    super.initState();
    _statut = widget.commande['statut'] as String;
  }

  void _enregistrer() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Statut mis à jour')),
    );
    // On renvoie la commande modifiée à la liste
    Navigator.pop(context, {...widget.commande, 'statut': _statut});
  }

  // Carte blanche avec un titre, pour regrouper les infos
  Widget _section(String titre, List<Widget> enfants) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: aubergine,
            ),
          ),
          const SizedBox(height: 10),
          ...enfants,
        ],
      ),
    );
  }

  Widget _ligne(String label, Widget valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: valeur),
        ],
      ),
    );
  }

  Widget _texte(String t) =>
      Text(t, style: const TextStyle(fontWeight: FontWeight.w500));

  @override
  Widget build(BuildContext context) {
    final c = widget.commande;
    final image = c['image'] as Uint8List?;
    final texte = c['texte'] as String?;
    final taille = c['taille'] as String?;
    final couleur = c['couleur'] as String?;
    final quantite = c['quantite'] as int;
    final prix = (c['prix'] as num).toDouble();
    final total = prix * quantite;

    return Scaffold(
      appBar: AppBar(title: Text('Commande ${c['id']}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---- Statut ----
            _section('Statut de la commande', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: statutsCommande
                    .map((s) => ChoiceChip(
                          label: Text(s),
                          selected: _statut == s,
                          selectedColor: couleurStatut(s).withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            color: _statut == s ? couleurStatut(s) : null,
                            fontWeight: _statut == s ? FontWeight.bold : null,
                          ),
                          onSelected: (_) => setState(() => _statut = s),
                        ))
                    .toList(),
              ),
            ]),

            // ---- Client ----
            _section('Client', [
              _ligne('Nom', _texte(c['client'] ?? '')),
              _ligne('Téléphone', _texte(c['telephone'] ?? '-')),
              _ligne('Adresse', _texte(c['adresse'] ?? '-')),
              _ligne('Date', _texte(formaterDate(c['date'] as DateTime))),
            ]),

            // ---- Produit ----
            _section('Produit commandé', [
              _ligne('Produit', _texte(c['produit'] ?? '')),
              if (taille != null) _ligne('Taille', _texte(taille)),
              if (couleur != null)
                _ligne(
                  'Couleur',
                  Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: couleursProduit[couleur],
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _texte(couleur),
                    ],
                  ),
                ),
              _ligne('Quantité', _texte('$quantite')),
              _ligne('Prix unitaire', _texte('${prix.toStringAsFixed(2)} MAD')),
              _ligne(
                'Total',
                Text(
                  '${total.toStringAsFixed(2)} MAD',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: aubergine,
                  ),
                ),
              ),
            ]),

            // ---- Personnalisation du client ----
            _section('Personnalisation du client', [
              _ligne(
                'Texte',
                _texte(
                  (texte == null || texte.isEmpty) ? 'Aucun texte' : texte,
                ),
              ),
              const Text('Image', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height: 200,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: aubergine.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: image == null
                    ? const Center(child: Text('Aucune image envoyée'))
                    : Image.memory(image, fit: BoxFit.contain),
              ),
              if (image != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: télécharger l'image depuis le stockage
                      // (à brancher quand l'équipe aura choisi le backend)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Téléchargement : à brancher')),
                      );
                    },
                    icon: const Icon(Icons.download_outlined),
                    label: const Text("Télécharger l'image"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: aubergine,
                      side: const BorderSide(color: aubergine),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ]),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _enregistrer,
                child: const Text('Enregistrer le statut'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}