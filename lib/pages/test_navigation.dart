
import 'package:flutter/material.dart';
import 'details_produits.dart';
import 'profil_utilisateur.dart';
import 'historique_commandes.dart';
import '../models/produit.dart';

class TestNavigation extends StatelessWidget {
  const TestNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4),

      appBar: AppBar(
        title: Text("Memories Shop - Test"),
        backgroundColor: Color(0xFFFDF8F4),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 450),

          child: Padding(
            padding: EdgeInsets.all(20),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Mes interfaces Flutter",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailsProduits(
                            produit: Produit(
                              id: 1,
                              nom: "T-shirt classique",
                              categorie: "T-shirts",
                              description:
                                  "Personnalisez votre T-shirt avec votre photo.",
                              prix: 149,
                              image: "assets/images/tshirt.webp",
                              couleurs: [
                                "Blanc",
                                "Noir",
                                "Rose",
                                "Bleu"
                              ],
                              tailles: ["S", "M", "L", "XL"],
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text("Détails d'un produit"),
                  ),
                ),

                SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProfilUtilisateur(),
                        ),
                      );
                    },
                    child: Text("Mon profil"),
                  ),
                ),

                SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              HistoriqueCommandes(),
                        ),
                      );
                    },
                    child: Text("Mes commandes"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
