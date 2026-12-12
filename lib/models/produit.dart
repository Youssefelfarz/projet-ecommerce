import 'package:flutter/foundation.dart';

@immutable
class Produit {
  final int id;
  final String nom;
  final String categorie;
  final String description;
  final double prix;
  final String image;
  final Uint8List? imageBytes;

  final List<String> couleurs;
  final List<String> tailles;

  final int stock;
  final bool disponible;

  final String? coupe;
  final String? couleur;
  final String? matiere;

  Produit({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.description,
    required this.prix,
    required this.image,
    required List<String> couleurs,
    required List<String> tailles,
    this.stock = 0,
    this.disponible = true,
    this.coupe,
    this.couleur,
    this.matiere,
    Uint8List? imageBytes,
  }) : couleurs = List<String>.unmodifiable(couleurs),
       tailles = List<String>.unmodifiable(tailles),
       imageBytes = imageBytes == null
           ? null
           : Uint8List.fromList(imageBytes).asUnmodifiableView();

  bool get isAvailable => disponible && stock > 0;

  bool get hasSizes => tailles.isNotEmpty;

  List<String> get availableColors {
    if (couleurs.isNotEmpty) {
      return couleurs;
    }

    if (couleur != null) {
      return [couleur!];
    }

    return [];
  }

  factory Produit.fromMap(Map<String, dynamic> data, {required int id}) {
    return Produit(
      id: id,
      nom: data['nom'] as String? ?? '',
      categorie: data['categorie'] as String? ?? '',
      description: data['description'] as String? ?? '',
      prix: (data['prix'] as num).toDouble(),
      image: data['imageAsset'] as String? ?? '',
      imageBytes: data['image'] as Uint8List?,
      stock: (data['stock'] as num).toInt(),
      disponible: data['disponible'] as bool? ?? true,
      coupe: data['coupe'] as String?,
      couleur: data['couleur'] as String?,
      matiere: data['matiere'] as String?,
      couleurs: List<String>.from(data['couleurs'] ?? []),
      tailles: List<String>.from(data['tailles'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'categorie': categorie,
      'description': description,
      'prix': prix,
      'stock': stock,
      'disponible': disponible,
      'coupe': coupe,
      'couleur': couleur,
      'matiere': matiere,
      'couleurs': List<String>.from(couleurs),
      'tailles': List<String>.from(tailles),
      'image': imageBytes == null ? null : Uint8List.fromList(imageBytes!),
      'imageAsset': image.isEmpty ? null : image,
    };
  }
}
