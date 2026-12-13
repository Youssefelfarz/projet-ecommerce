import 'historique_commandes.dart';
import '../widgets/logout_button.dart';
import '../state/auth_controller.dart';
import '../services/api_client.dart';

import 'package:flutter/material.dart';

class ProfilUtilisateur extends StatefulWidget {
  const ProfilUtilisateur({super.key});

  @override
  State<ProfilUtilisateur> createState() {
    return _ProfilUtilisateur();
  }
}

class _ProfilUtilisateur extends State<ProfilUtilisateur> {
  final AuthController _auth = AuthController.instance;

  final nomController = TextEditingController();
  final emailController = TextEditingController();
  final telephoneController = TextEditingController();
  final adresseController = TextEditingController();

  bool modification = false;

  @override
  void initState() {
    super.initState();

    final user = _auth.currentUser;

    if (user != null) {
      nomController.text = user.nom;
      emailController.text = user.email;
      telephoneController.text = user.telephone;
      adresseController.text = user.adresse;
    }
  }

    Future<void> enregistrerProfil() async {
    try {
      await _auth.updateProfileRemote(
        nom: nomController.text,
        email: emailController.text,
        telephone: telephoneController.text,
        adresse: adresseController.text,
      );

      if (!mounted) return;

      setState(() {
        modification = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès !')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    adresseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4),

      appBar: AppBar(
        title: const Text("Mon profil"),
        backgroundColor: const Color(0xFFFDF8F4),

        actions: const [LogoutButton()],
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),

          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 600),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.purple.shade100,
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.purple,
                          ),
                        ),

                        SizedBox(height: 12),

                        Text(
                          "Mon compte",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text("Gérez vos informations personnelles"),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  Container(
                    padding: EdgeInsets.all(25),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Informations personnelles",
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 20),

                        TextField(
                          controller: nomController,
                          readOnly: !modification,
                          decoration: InputDecoration(
                            labelText: "Nom complet",
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),

                        SizedBox(height: 18),

                        TextField(
                          controller: emailController,
                          readOnly: !modification,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Adresse email",
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),

                        SizedBox(height: 18),

                        TextField(
                          controller: telephoneController,
                          readOnly: !modification,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: "Téléphone",
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),

                        SizedBox(height: 18),

                        TextField(
                          controller: adresseController,
                          readOnly: !modification,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: "Adresse de livraison",
                            prefixIcon: Icon(Icons.location_on_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),

                        SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          height: 48,

                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (modification) {
                                enregistrerProfil();
                              } else {
                                setState(() {
                                  modification = true;
                                });
                              }
                            },

                            icon: Icon(modification ? Icons.save : Icons.edit),

                            label: Text(
                              modification
                                  ? "Enregistrer"
                                  : "Modifier mon profil",
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,

                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HistoriqueCommandes(),
                          ),
                        );
                      },

                      icon: const Icon(Icons.receipt_long_outlined),

                      label: const Text("Mes commandes"),
                    ),
                  ),
                  SizedBox(height: 20),

                  Text(
                    "Vos modifications restent locales pour le moment. Elles seront sauvegardées dans PostgreSQL après l'intégration du backend.",
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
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
