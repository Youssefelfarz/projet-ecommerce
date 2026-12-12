import 'package:projet_ecommerce/models/produit.dart';

const String productImagesPath = 'assets/images/produits/';

List<Produit> createInitialCatalogue() {
  int nextId = 1;

  Produit tshirt(String coupe, String fichier, double prix) {
    return Produit(
      id: nextId++,
      nom: 'T-shirt $coupe',
      categorie: 'T-shirts',
      description: '',
      prix: prix,
      image: '$productImagesPath$fichier',
      stock: 30,
      disponible: true,
      coupe: coupe,
      matiere: 'Coton',
      couleurs: const [
        'Noir',
        'Lavande',
        'Vert sauge',
        'Rose poudré',
      ],
      tailles: const ['S', 'M', 'L', 'XL'],
    );
  }

  Produit accessoire(
    String categorie,
    String couleur,
    String fichier,
    double prix,
    String matiere,
  ) {
    final nom = categorie == 'Mugs' ? 'Mug' : 'Sac';

    return Produit(
      id: nextId++,
      nom: '$nom $couleur',
      categorie: categorie,
      description: '',
      prix: prix,
      image: '$productImagesPath$fichier',
      stock: 20,
      disponible: true,
      couleur: couleur,
      matiere: matiere,
      couleurs: const [],
      tailles: const [],
    );
  }

  const colorFiles = {
    'Noir': 'Noir',
    'Marron chocolat': 'Marron_chocolat',
    'Bleu marine': 'Bleu_marine',
    'Vert sapin': 'Vert_sapin',
    'Rose poudré': 'Rose_poudre',
    'Lavande': 'Lavande',
    'Bleu ciel': 'Bleu_ciel',
    'Vert sauge': 'Vert_sauge',
  };

  return [
    tshirt('Classique', 'T-shirt_classique.png', 99),
    tshirt('Oversize', 'T-shirt_oversize.png', 119),
    tshirt('Manches longues', 'T-shirt_manches_longues.png', 129),
    tshirt('Ajusté', 'T-shirt_ajuste.png', 99),

    for (final entry in colorFiles.entries)
      accessoire(
        'Mugs',
        entry.key,
        'Mug_${entry.value}.webp',
        49,
        'Verre',
      ),

    for (final entry in colorFiles.entries)
      accessoire(
        'Sacs',
        entry.key,
        'Sac_${entry.value}.webp',
        149,
        'Toile',
      ),
  ];
}