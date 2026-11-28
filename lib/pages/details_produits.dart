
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
  final ImagePicker picker = ImagePicker();

  XFile? imageChoisie;
  Uint8List? imageBytes;

  @override
  void initState() {
    super.initState();

    couleurChoisie = widget.produit.couleurs.isNotEmpty
        ? widget.produit.couleurs.first
        : null;

    tailleChoisie = widget.produit.tailles.isNotEmpty
        ? widget.produit.tailles.first
        : null;
  }

  Future<void> choisirImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.length > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("L'image ne doit pas dépasser 5 Mo."),
          ),
        );
        return;
      }

      final nom = image.name.toLowerCase();

      if (!nom.endsWith(".jpg") &&
          !nom.endsWith(".jpeg") &&
          !nom.endsWith(".png") &&
          !nom.endsWith(".webp")) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Choisissez une image JPG, PNG ou WEBP."),
          ),
        );
        return;
      }

      setState(() {
        imageChoisie = image;
        imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Impossible de sélectionner cette image."),
        ),
      );
    }
  }

  void supprimerImage() {
    setState(() {
      imageChoisie = null;
      imageBytes = null;
    });
  }

  void ajouterAuPanier() {
    if (imageChoisie == null && messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Ajoutez une photo ou un message pour personnaliser le produit.",
          ),
        ),
      );
      return;
    }

    // Préparation des informations à envoyer au panier.
    // Le panier réel sera connecté avec ton coéquipier.
    final personnalisation = {
      "produitId": widget.produit.id,
      "nom": widget.produit.nom,
      "prixUnitaire": widget.produit.prix,
      "couleur": couleurChoisie,
      "taille": tailleChoisie,
      "quantite": quantite,
      "message": messageController.text.trim(),
      "imageNom": imageChoisie?.name,
      "prixTotal": quantite * widget.produit.prix,
    };

    debugPrint(personnalisation.toString());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Personnalisation prête ! Connexion au panier à venir.",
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
    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4),

      appBar: AppBar(
        title: Text("Détails du produit"),
        backgroundColor: Color(0xFFFDF8F4),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),

          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1100),

              child: LayoutBuilder(
                builder: (context, constraints) {
                  bool grandEcran = constraints.maxWidth > 700;

                  Widget partieImage = Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: grandEcran ? 400 : 280,
                        padding: EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: Image.asset(
                          widget.produit.image,
                          fit: BoxFit.contain,

                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 80,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 20),

                      if (imageBytes != null) ...[
                        Text(
                          "Votre design sélectionné",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        Container(
                          width: 220,
                          height: 220,
                          padding: EdgeInsets.all(10),

                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),

                          child: Image.memory(
                            imageBytes!,
                            fit: BoxFit.contain,
                          ),
                        ),

                        TextButton.icon(
                          onPressed: supprimerImage,
                          icon: Icon(Icons.delete_outline),
                          label: Text("Supprimer l'image"),
                        ),
                      ],
                    ],
                  );

                  Widget partiePersonnalisation = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.produit.nom,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        "${widget.produit.prix} DH",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(widget.produit.description),

                      SizedBox(height: 25),

                      if (widget.produit.couleurs.isNotEmpty) ...[
                        Text(
                          "Choisissez une couleur :",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        DropdownButton<String>(
                          value: couleurChoisie,
                          isExpanded: true,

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
                          "Choisissez une taille :",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        DropdownButton<String>(
                          value: tailleChoisie,
                          isExpanded: true,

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
                        "Ajoutez votre photo ou design :",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      ElevatedButton.icon(
                        onPressed: choisirImage,
                        icon: Icon(Icons.upload_file),
                        label: Text("Choisir une image"),
                      ),

                      if (imageChoisie != null)
                        Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            "Image : ${imageChoisie!.name}",
                          ),
                        ),

                      SizedBox(height: 20),

                      Text(
                        "Ajoutez un message personnalisé :",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      TextField(
                        controller: messageController,
                        maxLength: 50,

                        onChanged: (valeur) {
                          setState(() {});
                        },

                        decoration: InputDecoration(
                          labelText: "Votre message",
                          hintText: "Ex : Best Friends Forever",
                          border: OutlineInputBorder(),
                        ),
                      ),

                      SizedBox(height: 20),

                      Row(
                        children: [
                          Text(
                            "Quantité :",
                            style: TextStyle(fontSize: 18),
                          ),

                          IconButton(
                            onPressed: quantite > 1
                                ? () {
                                    setState(() {
                                      quantite--;
                                    });
                                  }
                                : null,
                            icon: Icon(Icons.remove_circle_outline),
                          ),

                          Text(
                            "$quantite",
                            style: TextStyle(fontSize: 18),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                quantite++;
                              });
                            },
                            icon: Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Résumé de personnalisation",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 15),

                            Text("Produit : ${widget.produit.nom}"),

                            if (couleurChoisie != null)
                              Text("Couleur : $couleurChoisie"),

                            if (tailleChoisie != null)
                              Text("Taille : $tailleChoisie"),

                            Text("Quantité : $quantite"),

                            Text(
                              "Photo : ${imageChoisie?.name ?? 'Aucune'}",
                            ),

                            Text(
                              "Message : ${messageController.text.trim().isEmpty ? 'Aucun' : messageController.text}",
                            ),

                            Divider(height: 30),

                            Text(
                              "Prix total : ${quantite * widget.produit.prix} DH",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: ElevatedButton.icon(
                          onPressed: ajouterAuPanier,
                          icon: Icon(Icons.shopping_cart),
                          label: Text("Ajouter au panier"),
                        ),
                      ),

                      SizedBox(height: 20),
                    ],
                  );

                  if (grandEcran) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: partieImage),
                        SizedBox(width: 40),
                        Expanded(child: partiePersonnalisation),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        partieImage,
                        SizedBox(height: 30),
                        partiePersonnalisation,
                      ],
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
