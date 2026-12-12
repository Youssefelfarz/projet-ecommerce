import 'package:flutter/material.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

const aubergine = Color(0xFF5E2750);

const Map<String, Color> couleursProduit = {
  'Noir': Color(0xFF212121),
  'Marron chocolat': Color(0xFF4E2F22),
  'Bleu marine': Color(0xFF1F2A44),
  'Vert sapin': Color(0xFF1E4D3A),
  'Rose poudré': Color(0xFFE8B4BC),
  'Lavande': Color(0xFFB9A6D9),
  'Bleu ciel': Color(0xFF87CEEB),
  'Vert sauge': Color(0xFF9CAF88),
};

const List<String> coupesTshirt = [
  'Classique',
  'Oversize',
  'Manches longues',
  'Ajusté',
];

// Nom au singulier de chaque catégorie, pour composer le nom du produit
const Map<String, String> nomCategorie = {
  'T-shirts': 'T-shirt',
  'Mugs': 'Mug',
  'Sacs': 'Sac',
};

class Formulaire extends StatefulWidget {
  final Map<String, dynamic>? produit; // null = ajout, rempli = modification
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

class _FormulaireState extends State<Formulaire> {
  static const int _stockMax = 100;
  final _formkey = GlobalKey<FormState>();
  String? _categorie;
  late final TextEditingController _prix;
  late final TextEditingController _stock;
  late final TextEditingController _description;

  final List<String> _categories = ['T-shirts', 'Mugs', 'Sacs'];

  bool get _estTshirt => _categorie == 'T-shirts';

  // T-shirts : la coupe (Classique, Oversize...) et les couleurs au choix du client
  String? _coupe;
  final Set<String> _couleurs = {};

  // Mugs et Sacs : une seule couleur par produit (pas de choix pour le client)
  String? _couleur;

  // Matière selon la catégorie
  // (tissu pour T-shirts et Sacs, plastique ou verre pour les Mugs)
  static const Map<String, List<String>> _matieres = {
    'T-shirts': ['Coton', 'Polyester', 'Lin', 'Coton-polyester'],
    'Mugs': ['Plastique', 'Verre'],
    'Sacs': ['Toile', 'Coton', 'Nylon', 'Cuir synthétique'],
  };
  String? _matiere;

  // MODIFIÉ : les tailles ne concernent plus que les T-shirts
  static const List<String> _toutesTailles = ['S', 'M', 'L', 'XL'];
  final Set<String> _tailles = {};

  // Tailles cochées, en abrégé (ex : "S-M-L")
  String get _taillesCourtes =>
      _estTshirt ? _toutesTailles.where(_tailles.contains).join('-') : '';

  // MODIFIÉ : nom composé automatiquement
  //  - T-shirt : "T-shirt" + coupe          (ex : "T-shirt Oversize")
  //  - Mug, Sac : catégorie + couleur       (ex : "Mug Lavande")
  String? get _nomAuto {
    final c = _categorie;
    if (c == null) return null;
    final base = nomCategorie[c] ?? c;
    final suite = _estTshirt ? _coupe : _couleur;
    return suite == null ? base : '$base $suite';
  }

  Uint8List? _imageBytes;
  // NOUVEAU : image du produit prise dans le dossier assets du projet
  String? _imageAsset;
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
    setState(() {
      _imageBytes = null;
      _imageAsset = null;
    });
  }

  void _enregistrer() {
    if (!_formkey.currentState!.validate()) return;

    final produit = {
      'nom': _nomAuto ?? '',
      'prix': double.parse(_prix.text.replaceAll(',', '.')),
      'stock': int.parse(_stock.text),
      'description': _description.text.trim(),
      'categorie': _categorie,
      'image': _imageBytes,
      'imageAsset': _imageAsset,
      'disponible': _disponible,
      'matiere': _matiere,
      // T-shirts uniquement
      'coupe': _estTshirt ? _coupe : null,
      'couleurs': _estTshirt
          ? couleursProduit.keys.where(_couleurs.contains).toList()
          : <String>[],
      'tailles': _estTshirt
          ? _toutesTailles.where(_tailles.contains).toList()
          : <String>[],
      // Mugs et Sacs uniquement
      'couleur': _estTshirt ? null : _couleur,
    };

    widget.onSubmit(produit);
  }

  @override
  void initState() {
    super.initState();
    final p = widget.produit;
    _stock = TextEditingController(text: p?['stock']?.toString() ?? '');
    _prix = TextEditingController(text: p?['prix']?.toString() ?? '');
    _description = TextEditingController(text: p?['description'] ?? '');
    _categorie = p?['categorie'];
    _disponible = p?['disponible'] ?? true;
    _imageBytes = p?['image'] as Uint8List?;
    _imageAsset = p?['imageAsset'];
    _coupe = p?['coupe'];
    _couleur = p?['couleur'];
    _couleurs.addAll(List<String>.from(p?['couleurs'] ?? []));
    _matiere = p?['matiere'];
    _tailles.addAll(List<String>.from(p?['tailles'] ?? []));
  }

  @override
  void dispose() {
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
    final iconeVide = Icon(Icons.image_outlined, color: couleurs.primary);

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
            // MODIFIÉ : photo choisie > image du dossier assets > icône
            child: _imageBytes != null
                ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                : (_imageAsset != null
                      ? Image.asset(
                          _imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => iconeVide,
                        )
                      : iconeVide),
          ),
          const SizedBox(width: 12),

          // Milieu : nom en gras, 2e ligne, prix en gras
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ligne 1 : nom complet (ex : T-shirt Oversize, Mug Lavande)
                Text(
                  _nomAuto ?? 'Nom du produit',
                  style: gras,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // Ligne 2 : tailles abrégées (T-shirts) ou matière + couleur (Mugs, Sacs)
                Row(
                  children: [
                    Text(
                      _estTshirt
                          ? (_taillesCourtes.isEmpty
                                ? 'Tailles'
                                : _taillesCourtes)
                          : (_matiere ?? ''),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    if (!_estTshirt && _couleur != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: couleursProduit[_couleur],
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey),
                        ),
                      ),
                    ],
                  ],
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
  Widget build(BuildContext context) {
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
                    label: Text(
                      (_imageBytes == null && _imageAsset == null)
                          ? 'Choisir une photo'
                          : 'Changer la photo',
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
              if (_imageBytes != null || _imageAsset != null) ...[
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

          // (le champ "Nom du produit" n'existe pas : le nom est composé
          //  automatiquement, voir _nomAuto)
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
            },
          ),
          SizedBox(height: 25),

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
          SizedBox(height: 25),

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
          SizedBox(height: 25),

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
                .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                .toList(),
            onChanged: (valeur) {
              setState(() {
                _categorie = valeur;
                // On efface ce qui ne concerne pas la nouvelle catégorie
                if (_estTshirt) {
                  _couleur = null;
                } else {
                  _coupe = null;
                  _couleurs.clear();
                  _tailles.clear();
                }
                if (!(_matieres[_categorie] ?? []).contains(_matiere)) {
                  _matiere = null;
                }
              });
            },
            validator: (v) => v == null ? 'Choisis une catégorie' : null,
          ),
          SizedBox(height: 25),

          // NOUVEAU : T-shirts -> la coupe
          if (_estTshirt) ...[
            DropdownButtonFormField<String>(
              initialValue: _coupe,
              decoration: InputDecoration(
                labelText: 'Coupe',
                prefixIcon: const Icon(Icons.checkroom_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: coupesTshirt
                  .map(
                    (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                  )
                  .toList(),
              onChanged: (valeur) {
                setState(() {
                  _coupe = valeur;
                });
              },
              validator: (v) => v == null ? 'Choisis une coupe' : null,
            ),
            SizedBox(height: 25),
          ],

          // MODIFIÉ : Mugs et Sacs -> une seule couleur pour le produit
          if (_categorie != null && !_estTshirt) ...[
            DropdownButtonFormField<String>(
              initialValue: _couleur,
              decoration: InputDecoration(
                labelText: 'Couleur du produit',
                prefixIcon: const Icon(Icons.palette_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: couleursProduit.entries
                  .map(
                    (e) => DropdownMenuItem<String>(
                      value: e.key,
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: e.value,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(e.key),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (valeur) {
                setState(() {
                  _couleur = valeur;
                });
              },
              validator: (v) => v == null ? 'Choisis une couleur' : null,
            ),
            SizedBox(height: 25),
          ],

          // Matière (liste différente selon la catégorie)
          if (_categorie != null) ...[
            DropdownButtonFormField<String>(
              // la clé force le champ à se reconstruire quand la catégorie change
              key: ValueKey(_categorie),
              initialValue: _matiere,
              decoration: InputDecoration(
                labelText: _categorie == 'Mugs' ? 'Matière' : 'Type de tissu',
                prefixIcon: const Icon(Icons.texture_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: (_matieres[_categorie] ?? [])
                  .map(
                    (m) => DropdownMenuItem<String>(value: m, child: Text(m)),
                  )
                  .toList(),
              onChanged: (valeur) {
                setState(() {
                  _matiere = valeur;
                });
              },
              validator: (v) => v == null
                  ? (_categorie == 'Mugs'
                        ? 'Choisis une matière'
                        : 'Choisis un type de tissu')
                  : null,
            ),
            SizedBox(height: 25),
          ],

          // T-shirts : couleurs au choix du client (plusieurs possibles)
          if (_estTshirt) ...[
            FormField<Set<String>>(
              initialValue: _couleurs,
              validator: (_) =>
                  _couleurs.isEmpty ? 'Choisis au moins une couleur' : null,
              builder: (state) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Couleurs disponibles (au choix du client)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: couleursProduit.entries
                        .map(
                          (e) => FilterChip(
                            avatar: CircleAvatar(
                              backgroundColor: e.value,
                              child: const SizedBox.shrink(),
                            ),
                            label: Text(e.key),
                            selected: _couleurs.contains(e.key),
                            selectedColor: aubergine.withValues(alpha: 0.2),
                            checkmarkColor: aubergine,
                            onSelected: (choisi) {
                              setState(() {
                                if (choisi) {
                                  _couleurs.add(e.key);
                                } else {
                                  _couleurs.remove(e.key);
                                }
                              });
                              state.didChange(_couleurs);
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (state.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        state.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 25),

            // Tailles (T-shirts uniquement)
            FormField<Set<String>>(
              initialValue: _tailles,
              validator: (_) =>
                  _tailles.isEmpty ? 'Choisis au moins une taille' : null,
              builder: (state) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tailles disponibles',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _toutesTailles
                        .map(
                          (t) => FilterChip(
                            label: Text(t),
                            selected: _tailles.contains(t),
                            selectedColor: aubergine.withValues(alpha: 0.2),
                            checkmarkColor: aubergine,
                            onSelected: (choisi) {
                              setState(() {
                                if (choisi) {
                                  _tailles.add(t);
                                } else {
                                  _tailles.remove(t);
                                }
                              });
                              state.didChange(_tailles);
                            },
                          ),
                        )
                        .toList(),
                  ),
                  if (state.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        state.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 25),
          ],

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
          SizedBox(height: 25),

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
