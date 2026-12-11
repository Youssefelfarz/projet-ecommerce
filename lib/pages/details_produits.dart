
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

import '../models/produit.dart';

class DetailsProduits extends StatefulWidget {
  final Produit produit;

  const DetailsProduits({
    super.key,
    required this.produit,
  });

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

  @override
  void initState() {
    super.initState();

    if (widget.produit.couleurs.isNotEmpty) {
      couleurChoisie = widget.produit.couleurs.first;

      if (widget.produit.couleurs.contains("Noir")) {
        couleurChoisie = "Noir";
      }
    }

    if (widget.produit.tailles.isNotEmpty) {
      tailleChoisie = widget.produit.tailles.first;
    }
  }

  String imageSelonCouleur() {
    if (couleurChoisie == null) {
      return widget.produit.image;
    }

    String couleur = couleurChoisie!.replaceAll(" ", "_").replaceAll("é", "e");

    if (widget.produit.categorie == "Mugs") {
      return "assets/images/Mug_$couleur.webp";
    }

    if (widget.produit.categorie == "Sacs") {
      return "assets/images/Sac_$couleur.webp";
    }

    return widget.produit.image;
  }

  Future<void> choisirImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? fichier = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (fichier != null) {
      final bytes = await fichier.readAsBytes();

      if (!mounted) {
        return;
      }

      if (bytes.length > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Image trop grande (maximum 5 Mo)."),
          ),
        );
        return;
      }

      final extension = fichier.name.split('.').last.toLowerCase();

      if (!["jpg", "jpeg", "png", "webp"].contains(extension)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Choisissez une image JPG, PNG ou WEBP."),
          ),
        );
        return;
      }

      setState(() {
        imageChoisie = fichier;
        imageBytes = bytes;
      });
    }
  }

  void ajouterAuPanier() {
    if (couleurChoisie == null &&
        widget.produit.couleurs.isNotEmpty) {
      return;
    }

    if (tailleChoisie == null &&
        widget.produit.tailles.isNotEmpty) {
      return;
    }

    // À connecter au vrai panier de votre équipe.
    debugPrint("Produit : ${widget.produit.nom}");
    debugPrint("Couleur : $couleurChoisie");
    debugPrint("Taille : $tailleChoisie");
    debugPrint("Quantité : $quantite");
    debugPrint("Message : ${messageController.text}");
    debugPrint("Image : ${imageChoisie?.name}");
    debugPrint("Total : ${widget.produit.prix * quantite} DH");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Personnalisation prête ! Connexion au panier à faire.",
        ),
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int total = widget.produit.prix * quantite;

    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4),

      appBar: AppBar(
        title: Text("Détails du produit"),
        backgroundColor: Color(0xFFFDF8F4),
      ),

      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 900),

            child: Padding(
              padding: EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 350,
                      height: 300,
                      padding: EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: Image.asset(
                        imageSelonCouleur(),
                        fit: BoxFit.contain,

                        errorBuilder: (context, error, stackTrace) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                size: 60,
                              ),
                              Text("Image introuvable"),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  SizedBox(height: 25),

                  Text(
                    widget.produit.nom,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    widget.produit.description,
                    style: TextStyle(fontSize: 16),
                  ),

                  SizedBox(height: 15),

                  Text(
                    "${widget.produit.prix} DH",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),

                  SizedBox(height: 25),

                  if (widget.produit.couleurs.isNotEmpty) ...[
                    Text(
                      "Choisissez une couleur",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: couleurChoisie,
                      decoration: InputDecoration(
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

                    SizedBox(height: 20),
                  ],

                  if (widget.produit.tailles.isNotEmpty) ...[
                    Text(
                      "Choisissez une taille",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: tailleChoisie,

                      decoration: InputDecoration(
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

                    SizedBox(height: 20),
                  ],

                  Text(
                    "Quantité",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove),
                        onPressed: () {
                          if (quantite > 1) {
                            setState(() {
                              quantite--;
                            });
                          }
                        },
                      ),

                      Text(
                        "$quantite",
                        style: TextStyle(fontSize: 18),
                      ),

                      IconButton(
                        icon: Icon(Icons.add),
                        onPressed: () {
                          setState(() {
                            quantite++;
                          });
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Message personnalisé",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  TextField(
                    controller: messageController,
                    maxLines: 3,

                    decoration: InputDecoration(
                      hintText: "Écrivez votre message...",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  SizedBox(height: 20),

                  Text(
                    "Ajoutez votre photo ou design",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  ElevatedButton.icon(
                    onPressed: choisirImage,
                    icon: Icon(Icons.upload),
                    label: Text("Choisir une image"),
                  ),

                  if (imageBytes != null) ...[
                    SizedBox(height: 15),

                    Image.memory(
                      imageBytes!,
                      height: 160,
                      fit: BoxFit.contain,
                    ),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          imageChoisie = null;
                          imageBytes = null;
                        });
                      },
                      child: Text("Supprimer l'image"),
                    ),
                  ],

                  SizedBox(height: 25),

                  Divider(),

                  Text(
                    "Total : $total DH",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: ajouterAuPanier,

                      icon: Icon(Icons.shopping_cart),

                      label: Text("Ajouter au panier"),

                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.all(16),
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
