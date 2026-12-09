
import 'package:flutter/material.dart';
import 'details_produits.dart';
import 'profil_utilisateur.dart';
import 'historique_commandes.dart';
import '../models/produit.dart';
class TestNavigation extends StatelessWidget {
  const TestNavigation({super.key});

  @override
  Widget build(BuildContext context) {

    List<Produit> produits = [
      Produit(
        id: 1,
        nom: "T-shirt classique",
        categorie: "T-shirts",
        description: "T-shirt classique personnalisable",
        prix: 149,
        image: "assets/images/T-shirt_classique.png",
       couleurs: [
            "Noir",
            "Blanc",
            "Rose",
            "Bleu",
            "Rouge",
            "Vert",
           "Beige",
           "Mauve",
           ],
        tailles: ["S", "M", "L", "XL"],
      ),

      Produit(
        id: 2,
        nom: "T-shirt oversize",
        categorie: "T-shirts",
        description: "T-shirt oversize personnalisable",
        prix: 179,
        image: "assets/images/T-shirt_oversize.png",
       couleurs: [
         "Noir",
         "Blanc",
        "Rose",
         "Bleu",
         "Rouge",
        "Vert",
        "Beige",
        "Mauve",
        ],
        tailles: ["S", "M", "L", "XL"],
      ),

      
         Produit(
            id: 1,
             nom: "T-shirt classique",
               categorie: "T-shirts",
           description: "T-shirt classique personnalisable",
           prix: 149,
          image: "assets/images/T-shirt_classique.png",
            couleurs: [
           "Noir",
            "Blanc",
             "Rose",
            "Bleu",
             "Rouge",
             "Vert",
            "Beige",
             "Mauve",
         ],
  tailles: ["S", "M", "L", "XL"],
),


      Produit(
        id: 4,
        nom: "T-shirt manches longues",
        categorie: "T-shirts",
        description: "T-shirt manches longues personnalisable",
        prix: 189,
        image: "assets/images/T-shirt_manches_longues.png",
        couleurs: [
            "Noir",
            "Blanc",
            "Rose",
            "Bleu",
            "Rouge",
            "Vert",
            "Beige",
            "Mauve",
       ],
        tailles: ["S", "M", "L", "XL"],
      ),

      Produit(
        id: 5,
        nom: "Mug personnalisé",
        categorie: "Mugs",
        description: "Mug personnalisable avec votre photo",
        prix: 89,
        image: "assets/images/Mug_Noir.webp",
        couleurs: [
          "Bleu ciel",
          "Bleu marine",
          "Lavande",
          "Marron chocolat",
          "Noir",
          "Rose poudré",
          "Vert sapin",
          "Vert sauge",
        ],
        tailles: [],
      ),

      Produit(
        id: 6,
        nom: "Sac personnalisé",
        categorie: "Sacs",
        description: "Sac personnalisable avec votre design",
        prix: 99,
        image: "assets/images/Sac_Noir.webp",
        couleurs: [
          "Bleu ciel",
          "Bleu marine",
          "Lavande",
          "Marron chocolat",
          "Noir",
          "Rose poudré",
          "Vert sapin",
          "Vert sauge",
        ],
        tailles: [],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Memories Shop - Test"),
      ),

      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Text(
            "Tester les produits",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 20),

          ...produits.map((produit) {
            return Card(
              child: ListTile(
                leading: Image.asset(
                  produit.image,
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,

                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.image_not_supported);
                  },
                ),

                title: Text(produit.nom),
                subtitle: Text("${produit.prix} DH"),
                trailing: Icon(Icons.arrow_forward_ios),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailsProduits(
                        produit: produit,
                      ),
                    ),
                  );
                },
              ),
            );
          }),

          SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilUtilisateur(),
                ),
              );
            },
            child: Text("Mon profil"),
          ),

          SizedBox(height: 10),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoriqueCommandes(),
                ),
              );
            },
            child: Text("Mes commandes"),
          ),
        ],
      ),
    );
  }
}
