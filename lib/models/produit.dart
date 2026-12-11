class Produit {
  final int id;
  final String nom;
  final String categorie;
  final String description;
  final int prix;
  final String image;
  final List<String> couleurs;
  final List<String> tailles;

  Produit({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.description,
    required this.prix,
    required this.image,
    required this.couleurs,
    required this.tailles,
  });
}