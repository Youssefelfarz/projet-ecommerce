import 'package:flutter/material.dart';

import 'form_product.dart';

class UpdateProduct extends StatelessWidget {
  final Map<String, dynamic> produit;
  const UpdateProduct({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier un produit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Formulaire(
          produit: produit,
          texteBouton: 'Enregistrer les modifications',
          onSubmit: (data) {
            // TODO: mettre à jour le produit existant
            debugPrint('Modification : $data');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Produit modifié (test)')),
            );
            // NOUVEAU : on renvoie le produit modifié à la liste, puis on revient
            Navigator.pop(context, data);
          },
        ),
      ),
    );
  }
}
