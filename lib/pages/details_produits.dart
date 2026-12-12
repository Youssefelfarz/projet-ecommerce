import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:typed_data';

import '../models/produit.dart';
import '../models/cart_item.dart';
import '../state/cart_controller.dart';
import '../state/product_controller.dart';
import '../widgets/cart_button.dart';
import '../theme/shop_theme.dart';

class DetailsProduits extends StatefulWidget {
  final Produit produit;

  const DetailsProduits({super.key, required this.produit});

  @override
  State<DetailsProduits> createState() {
    return _DetailsProduits();
  }
}

class _DetailsProduits extends State<DetailsProduits> {
  int quantite = 1;

  String? couleurChoisie;
  String? tailleChoisie;

  final messageController = TextEditingController();

  XFile? imageChoisie;
  Uint8List? imageBytes;

  final CartController _cart = CartController.instance;
  final ProductController _catalogue = ProductController.instance;

  @override
  void initState() {
    super.initState();

    final couleurs = widget.produit.availableColors;

    if (couleurs.isNotEmpty) {
      couleurChoisie = couleurs.first;

      if (couleurs.contains('Noir')) {
        couleurChoisie = 'Noir';
      }
    }

    if (widget.produit.tailles.isNotEmpty) {
      tailleChoisie = widget.produit.tailles.first;
    }
  }

  void afficherMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  int get quantiteDansPanier {
    return _cart.items
        .where((item) => item.productId == widget.produit.id.toString())
        .fold(0, (sum, item) => sum + item.quantity);
  }

  int get stockRestant {
    final produit = _catalogue.getProductById(widget.produit.id);

    if (produit == null || !produit.isAvailable) {
      return 0;
    }

    final restant = produit.stock - quantiteDansPanier;

    return restant > 0 ? restant : 0;
  }

  Widget afficherImageProduit() {
    const fallback = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_not_supported, size: 60),
        Text('Image introuvable'),
      ],
    );

    Widget assetImage() {
      if (widget.produit.image.isEmpty) {
        return fallback;
      }

      return Image.asset(
        widget.produit.image,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return fallback;
        },
      );
    }

    if (widget.produit.imageBytes != null) {
      return Image.memory(
        widget.produit.imageBytes!,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return assetImage();
        },
      );
    }

    return assetImage();
  }

  Future<void> choisirImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? fichier = await picker.pickImage(source: ImageSource.gallery);

    if (fichier != null) {
      final bytes = await fichier.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 5 * 1024 * 1024) {
        afficherMessage('Image trop grande (maximum 5 Mo).');
        return;
      }

      final extension = fichier.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        afficherMessage('Choisissez une image JPG, PNG ou WEBP.');
        return;
      }

      setState(() {
        imageChoisie = fichier;
        imageBytes = bytes;
      });
    }
  }

  void ajouterAuPanier() {
    final produit = _catalogue.getProductById(widget.produit.id);

    if (produit == null || !produit.isAvailable) {
      afficherMessage('Ce produit est indisponible.');
      return;
    }

    if (!identical(produit, widget.produit)) {
      afficherMessage(
        'Le produit a été modifié. '
        'Veuillez rouvrir sa fiche.',
      );
      return;
    }

    if (produit.availableColors.isNotEmpty &&
        !produit.availableColors.contains(couleurChoisie)) {
      afficherMessage('Veuillez choisir une couleur.');
      return;
    }

    if (produit.tailles.isNotEmpty &&
        !produit.tailles.contains(tailleChoisie)) {
      afficherMessage('Veuillez choisir une taille.');
      return;
    }

    if (quantite > stockRestant) {
      afficherMessage('Stock insuffisant.');
      return;
    }

    final texte = messageController.text.trim();

    final article = CartItem(
      productId: produit.id.toString(),
      productName: produit.nom,
      category: produit.categorie,
      unitPrice: produit.prix,

      size: tailleChoisie,
      color: couleurChoisie,

      imageAsset: produit.image.isEmpty ? null : produit.image,

      productImage: produit.imageBytes,

      printText: texte.isEmpty ? null : texte,

      printImage: imageBytes == null ? null : Uint8List.fromList(imageBytes!),

      quantity: quantite,
    );

    try {
      _cart.add(article);

      setState(() {});

      afficherMessage('Produit ajouté au panier !');
    } on ArgumentError catch (error) {
      afficherMessage('${error.message}');
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double total = widget.produit.prix * quantite;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F4),

      appBar: AppBar(
        title: const Text('Détails du produit'),
        backgroundColor: const Color(0xFFFDF8F4),

        actions: const [CartButton()],
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Center(
                    child: Container(
                      width: 350,
                      height: 300,
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: afficherImageProduit(),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    widget.produit.nom,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    widget.produit.description,
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    formatPrice(widget.produit.prix),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),

                  const SizedBox(height: 25),

                  if (widget.produit.couleurs.isNotEmpty) ...[
                    const Text(
                      'Choisissez une couleur',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: couleurChoisie,

                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),

                      items: widget.produit.couleurs.map((couleur) {
                        return DropdownMenuItem<String>(
                          value: couleur,
                          child: Text(couleur),
                        );
                      }).toList(),

                      onChanged: (valeur) {
                        setState(() {
                          couleurChoisie = valeur;
                        });
                      },
                    ),

                    const SizedBox(height: 20),
                  ] else if (widget.produit.couleur != null) ...[
                    Text(
                      'Couleur : ${widget.produit.couleur}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],

                  if (widget.produit.tailles.isNotEmpty) ...[
                    const Text(
                      'Choisissez une taille',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: tailleChoisie,

                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),

                      items: widget.produit.tailles.map((taille) {
                        return DropdownMenuItem<String>(
                          value: taille,
                          child: Text(taille),
                        );
                      }).toList(),

                      onChanged: (valeur) {
                        setState(() {
                          tailleChoisie = valeur;
                        });
                      },
                    ),

                    const SizedBox(height: 20),
                  ],

                  const Text(
                    'Quantité',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),

                        onPressed: () {
                          if (quantite > 1) {
                            setState(() {
                              quantite--;
                            });
                          }
                        },
                      ),

                      Text('$quantite', style: const TextStyle(fontSize: 18)),

                      IconButton(
                        icon: const Icon(Icons.add),

                        onPressed: () {
                          if (quantite < stockRestant) {
                            setState(() {
                              quantite++;
                            });
                          } else {
                            afficherMessage('Stock maximum atteint.');
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Message personnalisé',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: messageController,
                    maxLines: 3,

                    decoration: const InputDecoration(
                      hintText: 'Écrivez votre message...',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Ajoutez votre photo ou design',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton.icon(
                    onPressed: choisirImage,
                    icon: const Icon(Icons.upload),
                    label: const Text('Choisir une image'),
                  ),

                  if (imageBytes != null) ...[
                    const SizedBox(height: 15),

                    Image.memory(imageBytes!, height: 160, fit: BoxFit.contain),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          imageChoisie = null;
                          imageBytes = null;
                        });
                      },

                      child: const Text("Supprimer l'image"),
                    ),
                  ],

                  const SizedBox(height: 25),

                  const Divider(),

                  Text(
                    'Total : ${formatPrice(total)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: ajouterAuPanier,

                      icon: const Icon(Icons.shopping_cart),

                      label: const Text('Ajouter au panier'),

                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
