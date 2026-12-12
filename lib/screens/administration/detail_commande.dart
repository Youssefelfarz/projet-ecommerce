import 'package:flutter/material.dart';

import 'dart:typed_data';

import 'form_product.dart' show aubergine, couleursProduit;
import '../../models/shop_order.dart';

const List<String> statutsCommande = OrderStatus.values;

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
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/'
    '${d.year}';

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
    Navigator.pop(context, {...widget.commande, 'statut': _statut});
  }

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

  Widget _texte(String t) {
    return Text(t, style: const TextStyle(fontWeight: FontWeight.w500));
  }

  Widget _imageProduit(Map<String, dynamic> p) {
    final bytes = p['imageProduit'] as Uint8List?;
    final asset = p['imageAsset'] as String?;

    const fallback = Icon(Icons.image_outlined, size: 40, color: aubergine);

    Widget assetImage() {
      if (asset == null || asset.isEmpty) {
        return fallback;
      }

      return Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => assetImage(),
      );
    }

    return assetImage();
  }

  Widget _produitCommande(Map<String, dynamic> p, int index) {
    final taille = p['taille'] as String?;
    final couleur = p['couleur'] as String?;

    final quantite = p['quantite'] as int;
    final prix = (p['prix'] as num).toDouble();

    final total = prix * quantite;

    return _section('Produit commandé ${index + 1}', [
      Center(
        child: Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(6),

          decoration: BoxDecoration(
            color: aubergine.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),

          child: _imageProduit(p),
        ),
      ),

      const SizedBox(height: 12),

      _ligne('Produit', _texte(p['produit'] ?? '')),

      if (p['categorie'] != null) _ligne('Catégorie', _texte(p['categorie'])),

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

              Expanded(child: _texte(couleur)),
            ],
          ),
        ),

      _ligne('Quantité', _texte('$quantite')),

      _ligne('Prix unitaire', _texte('${prix.toStringAsFixed(2)} MAD')),

      _ligne(
        'Total',
        Text(
          '${total.toStringAsFixed(2)} MAD',
          style: const TextStyle(fontWeight: FontWeight.bold, color: aubergine),
        ),
      ),
    ]);
  }

  Widget _personnalisation(Map<String, dynamic> p) {
    final image = p['image'] as Uint8List?;
    final texte = p['texte'] as String?;

    return _section('Personnalisation du client', [
      _ligne(
        'Texte',
        _texte(texte == null || texte.trim().isEmpty ? 'Aucun texte' : texte),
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
            : Image.memory(
                image,
                fit: BoxFit.contain,

                errorBuilder: (context, error, stackTrace) {
                  return const Center(child: Text('Image introuvable'));
                },
              ),
      ),

      if (image != null) ...[
        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          height: 48,

          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Téléchargement : à brancher')),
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
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.commande;

    final lignes = List<Map<String, dynamic>>.from(c['lignes']);

    final total = (c['total'] as num).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text('Commande ${c['id']}')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            _section('Statut de la commande', [
              Wrap(
                spacing: 8,
                runSpacing: 8,

                children: statutsCommande.map((s) {
                  return ChoiceChip(
                    label: Text(s),

                    selected: _statut == s,

                    selectedColor: couleurStatut(s).withValues(alpha: 0.2),

                    labelStyle: TextStyle(
                      color: _statut == s ? couleurStatut(s) : null,

                      fontWeight: _statut == s ? FontWeight.bold : null,
                    ),

                    onSelected: (_) {
                      setState(() {
                        _statut = s;
                      });
                    },
                  );
                }).toList(),
              ),
            ]),

            _section('Client', [
              _ligne('Nom', _texte(c['client'] ?? '')),

              _ligne('Téléphone', _texte(c['telephone'] ?? '-')),

              _ligne('Adresse', _texte(c['adresse'] ?? '-')),

              _ligne('Date', _texte(formaterDate(c['date'] as DateTime))),
            ]),

            for (int i = 0; i < lignes.length; i++) ...[
              _produitCommande(lignes[i], i),

              _personnalisation(lignes[i]),
            ],

            _section('Récapitulatif de la commande', [
              _ligne('Articles', _texte('${c['quantiteTotale']}')),

              _ligne(
                'Total',
                Text(
                  '${total.toStringAsFixed(2)} MAD',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: aubergine,
                  ),
                ),
              ),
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
