
import 'package:flutter/material.dart';

class HistoriqueCommandes extends StatefulWidget {
  const HistoriqueCommandes({super.key});

  @override
  State<HistoriqueCommandes> createState() {
    return _HistoriqueCommandes();
  }
}

class _HistoriqueCommandes extends State<HistoriqueCommandes> {

  // Données fictives pour tester l'interface.
  List<Map<String, dynamic>> commandes = [
    {
      "id": "CMD001",
      "date": "15/11/2026",
      "produit": "T-shirt personnalisé",
      "couleur": "Blanc",
      "taille": "M",
      "quantite": 2,
      "prix": 298,
      "statut": "Livrée",
      "message": "Best Friends Forever",
    },
    {
      "id": "CMD002",
      "date": "22/11/2026",
      "produit": "Mug personnalisé",
      "couleur": "Blanc",
      "taille": "Non applicable",
      "quantite": 1,
      "prix": 89,
      "statut": "En préparation",
      "message": "Happy Birthday",
    },
    {
      "id": "CMD003",
      "date": "25/11/2026",
      "produit": "Tote bag personnalisé",
      "couleur": "Beige",
      "taille": "Non applicable",
      "quantite": 1,
      "prix": 99,
      "statut": "En attente",
      "message": "My favorite memory",
    },
  ];

  void afficherDetails(Map<String, dynamic> commande) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Commande ${commande['id']}"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Produit : ${commande['produit']}"),
                SizedBox(height: 10),
                Text("Date : ${commande['date']}"),
                Text("Couleur : ${commande['couleur']}"),
                Text("Taille : ${commande['taille']}"),
                Text("Quantité : ${commande['quantite']}"),
                Text("Message : ${commande['message']}"),
                Text("Statut : ${commande['statut']}"),
                Divider(),
                Text(
                  "Total : ${commande['prix']} DH",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Fermer"),
            ),
          ],
        );
      },
    );
  }

  Color couleurStatut(String statut) {
    if (statut == "Livrée") {
      return Colors.green;
    } else if (statut == "En préparation") {
      return Colors.orange;
    } else {
      return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4),

      appBar: AppBar(
        title: Text("Mes commandes"),
        backgroundColor: Color(0xFFFDF8F4),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 850),

          child: commandes.isEmpty
              ? Center(
                  child: Text(
                    "Vous n'avez pas encore de commandes.",
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(20),
                  itemCount: commandes.length,

                  itemBuilder: (context, index) {
                    final commande = commandes[index];

                    return Card(
                      color: Colors.white,
                      margin: EdgeInsets.only(bottom: 16),

                      child: Padding(
                        padding: EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Commande ${commande['id']}",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Flexible(
                                  child: Text(
                                    "${commande['statut']}",
                                    style: TextStyle(
                                      color: couleurStatut(
                                        commande['statut'],
                                      ),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 10),

                            Text(
                              "Date : ${commande['date']}",
                              style: TextStyle(color: Colors.grey),
                            ),

                            SizedBox(height: 15),

                            Text(
                              "${commande['produit']}",
                              style: TextStyle(fontSize: 16),
                            ),

                            Text(
                              "Quantité : ${commande['quantite']}",
                            ),

                            SizedBox(height: 10),

                            Text(
                              "Total : ${commande['prix']} DH",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),

                            SizedBox(height: 15),

                            ElevatedButton.icon(
                              onPressed: () {
                                afficherDetails(commande);
                              },
                              icon: Icon(Icons.visibility_outlined),
                              label: Text("Voir les détails"),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
