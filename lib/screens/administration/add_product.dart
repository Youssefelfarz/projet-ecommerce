import 'package:flutter/material.dart';

import 'form_product.dart';

class AddProduct extends StatelessWidget {
  const AddProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un produit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Formulaire(
          onSubmit: (data) {
            // TODO: créer le produit (source de données à décider avec l'équipe)
            debugPrint('Ajout : $data');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Produit ajouté (test)')),
            );
            // NOUVEAU : on renvoie le produit à la liste, puis on revient
            Navigator.pop(context, data);
          },
        ),
      ),
    );
  }
}
