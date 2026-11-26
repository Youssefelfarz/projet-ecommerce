import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

const aubergine = Color(0xFF5E2750);

class Formulaire extends StatefulWidget {
  final Map<String, dynamic>? produit;   // null = ajout, rempli = modification
  final String texteBouton;
  final void Function(Map<String, dynamic> data) onSubmit;

  const Formulaire({
    super.key,
    this.produit,
    this.texteBouton = 'Enregistrer',
    required this.onSubmit,
  });

  @override
  State<Formulaire> createState() => _FormulaireState();
}
class _FormulaireState extends State<Formulaire>{
  static const int _stockMax = 100;
  final _formkey = GlobalKey<FormState>();
  String? _categorie;
  late final TextEditingController _nom;
  late final TextEditingController _prix;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  final List<String> _categories = [
  'Électronique',
  'Vêtements',
  'Beauté',
  'Livres',
  'Alimentation',
];
Uint8List? _imageBytes;          
final ImagePicker _picker = ImagePicker();

Future<void> _choisirImage() async {
  final fichier = await _picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 800,
  );
  if (fichier == null) return;                 
  final bytes = await fichier.readAsBytes();
  setState(() => _imageBytes = bytes);
}
bool _disponible = true;

void _supprimerImage() {
  setState(() => _imageBytes = null);
}

void _enregistrer() {
  if (!_formkey.currentState!.validate()) return;

  final produit = {
    'nom': _nom.text.trim(),
    'prix': double.parse(_prix.text.replaceAll(',', '.')),
    'stock': int.parse(_stock.text),
    'description': _description.text.trim(),
    'categorie': _categorie,
    'image': _imageBytes,
    'disponible': _disponible,
  };

  widget.onSubmit(produit);
}
  @override
void initState() {
  super.initState();
  final p = widget.produit;
  _nom = TextEditingController(text: p?['nom'] ?? '');
  _stock = TextEditingController(text: p?['stock']?.toString() ?? '');
  _prix = TextEditingController(text: p?['prix']?.toString() ?? '');
  _description = TextEditingController(text: p?['description'] ?? '');
  _categorie = p?['categorie'];
  _disponible = p?['disponible'] ?? true;
  _imageBytes = p?['image'] as Uint8List?;
}

  @override
void dispose() {
  _nom.dispose();
  _stock.dispose();
  _prix.dispose();
  _description.dispose();
  super.dispose();
}

Widget _apercu(BuildContext context) {
  final couleurs = Theme.of(context).colorScheme;
  final stock = int.tryParse(_stock.text) ?? 0;
  final pourcentage = (stock / _stockMax * 100).clamp(0, 100).round();
  final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
  const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);

  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
      ],
    ),
    child: Row(
      children: [
        // Gauche : la photo (la place reste réservée même sans photo)
        Container(
          width: 70,
          height: 70,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: couleurs.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: _imageBytes == null
              ? Icon(Icons.image_outlined, color: couleurs.primary)
              : Image.memory(_imageBytes!, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),

        // Milieu : titre en gras, catégorie, prix en gras
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _nom.text.isEmpty ? 'Nom du produit' : _nom.text,
                style: gras,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _categorie ?? 'Catégorie',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                prix == null ? '0 MAD' : '${prix.toStringAsFixed(2)} MAD',
                style: gras.copyWith(color: couleurs.primary),
              ),
            ],
          ),
        ),

        // Droite : pourcentage de stock
        Text('$pourcentage %', style: gras),
      ],
    ),
  );
}

  @override  
  Widget build( BuildContext context){
    return Form(
      key: _formkey,
      child: Column(
        children: [
          _apercu(context),
          const SizedBox(height: 25),

Row(
  children: [
    Expanded(
      child: SizedBox(
        height: 56,
        child: OutlinedButton.icon(
          onPressed: _choisirImage,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(_imageBytes == null ? 'Choisir une photo' : 'Changer la photo'),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    ),
    if (_imageBytes != null) ...[
      const SizedBox(width: 10),
      SizedBox(
        height: 56,
        width: 56,
        child: OutlinedButton(
          onPressed: _supprimerImage,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: aubergine,
            side: const BorderSide(color: aubergine),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Icon(Icons.delete_outline),
        ),
      ),
    ],
  ],
),
const SizedBox(height: 25),

          TextFormField(
            controller: _nom,
            onFieldSubmitted: (_) => setState(() {}),
            onTapOutside: (_) {
            FocusScope.of(context).unfocus();
            setState(() {});
                 },
            decoration: InputDecoration(
              labelText: "Nom du Produit :",
              prefixIcon: const Icon(Icons.inventory_2_outlined),
              border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              ),
            ),
            validator: (valeur) =>(valeur == null || valeur.trim().isEmpty) ? "Le nom est obligatoire !" : null ,
          ),
          SizedBox(height: 25,),

          TextFormField(
            controller: _stock,
            onFieldSubmitted: (_) => setState(() {}),
            onTapOutside: (_) {
            FocusScope.of(context).unfocus();
            setState(() {});
            },
            decoration: InputDecoration(
              labelText: "Stock du Produit :",
              prefixIcon: const Icon(Icons.warehouse_outlined),
              border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              ),
            ),
            validator: (valeur) {
              final sol = int.tryParse(valeur ?? " ");
              if (sol == null) return "Nombre invalide (entier)";
              if (sol < 0) return "Nombre invalide (positif)";
              return null;
            } ,
          ),
          SizedBox(height: 25,),

          TextFormField(
            controller: _prix,
            onFieldSubmitted: (_) => setState(() {}),
            onTapOutside: (_) {
            FocusScope.of(context).unfocus();
            setState(() {});
            },
            decoration: InputDecoration(
              labelText: "Prix du Produit :",
              prefixIcon: const Icon(Icons.payments_outlined),
              border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
             ),
            ),
            validator: (valeur) {
              final p = double.tryParse((valeur ?? '').replaceAll(',', '.'));
              if (p == null) return 'Prix invalide';
              if (p <= 0) return 'Le prix doit être supérieur à 0';
              return null;
            },
          ),
          SizedBox(height: 25,),

          TextFormField(
  controller: _description,
  maxLines: 4,
  textAlignVertical: TextAlignVertical.top,
  decoration: InputDecoration(
    labelText: "Description du Produit :",
    alignLabelWithHint: true,
    prefixIcon: const Padding(
  padding: EdgeInsets.only(bottom: 70),
  child: Icon(Icons.notes_outlined),
),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  ),
),
          SizedBox(height: 25,),

           DropdownButtonFormField<String>(
            initialValue: _categorie,
            decoration: InputDecoration(
            labelText: 'Catégorie',
            prefixIcon: const Icon(Icons.category_outlined),
            border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
           ),
           ),
            items: _categories
            .map((c) => DropdownMenuItem<String>(
            value: c,
            child: Text(c),
          ))

           .toList(),
            onChanged: (valeur) {
            setState(() {
           _categorie = valeur;
            });
            },
           validator: (v) => v == null ? 'Choisis une catégorie' : null,
          ),
          SizedBox(height: 25,),

          SwitchListTile(
            title: const Text('Statut du produit'),
            subtitle: Text(_disponible ? 'Disponible' : 'Indisponible'),
            value: _disponible,
             onChanged: (valeur) {
             setState(() {
             _disponible = valeur;
           });
            },
          ),
          SizedBox(height: 25,),


          SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
          onPressed: _enregistrer,
          child: Text(widget.texteBouton),
           ),
          ),

        ],
      ),
      );
  }
}