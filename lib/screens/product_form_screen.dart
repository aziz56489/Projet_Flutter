import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produit.dart';
import '../providers/produits_model.dart';
import '../services/api_service.dart';
import '../widgets/en_tete.dart';
import 'purchase_form_screen.dart' show lireNombre, validerNombre;

Future<void> ouvrirFormulaireProduit(BuildContext context) async {
  final nom = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ProductFormScreen()),
  );
  if (nom == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('$nom ajouté aux produits')));
}

/// Formulaire « Nouveau produit » : le produit est enregistré par l'API.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  /// Valeur du menu pour « + Nouvelle catégorie ».
  static const _nouvelle = '';

  static const _categoriesDeBase = [
    'Fruits et légumes',
    'Viandes et poissons',
    'Produits laitiers',
    'Épicerie',
  ];

  final _cleFormulaire = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _marche = TextEditingController();
  final _unite = TextEditingController(text: 'kg');
  final _prix = TextEditingController();
  final _nouvelleCategorie = TextEditingController();
  String? _categorie;
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    _marche.dispose();
    _unite.dispose();
    _prix.dispose();
    _nouvelleCategorie.dispose();
    super.dispose();
  }

  Set<String> _categories(ProduitsModel etat) => {
    ..._categoriesDeBase,
    ...etat.categories.where((c) => c.trim().isNotEmpty),
    if (_categorie != null && _categorie != _nouvelle) _categorie!,
  };

  /// La catégorie choisie ou saisie. « épicerie » redonne « Épicerie ».
  String _categorieFinale(ProduitsModel etat) {
    if (_categorie != _nouvelle) return _categorie!;
    final saisie = _nouvelleCategorie.text.trim();
    return _categories(etat).firstWhere(
      (c) => c.toLowerCase() == saisie.toLowerCase(),
      orElse: () => saisie,
    );
  }

  Future<void> _enregistrer() async {
    if (!_cleFormulaire.currentState!.validate()) return;
    final etat = context.read<ProduitsModel>();
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    final produit = Produit(
      id: 0, // le vrai id est attribué par le serveur
      nom: _nom.text.trim(),
      categorie: _categorieFinale(etat),
      marche: _marche.text.trim(),
      unite: _unite.text.trim(),
      prixMoyen: lireNombre(_prix.text)!,
      dateMaj: DateTime.now().toIso8601String().substring(0, 10),
    );
    try {
      await etat.ajouter(produit);
      if (mounted) Navigator.pop(context, produit.nom);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _envoi = false;
        _erreur = e.message;
      });
    }
  }

  String? _obligatoire(String? texte) =>
      texte == null || texte.trim().isEmpty ? 'Champ obligatoire' : null;

  Widget _champ(
    TextEditingController controleur,
    String libelle,
    IconData icone,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controleur,
      decoration: InputDecoration(labelText: libelle, prefixIcon: Icon(icone)),
      validator: _obligatoire,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final erreur = _erreur;
    final categories = _categories(context.watch<ProduitsModel>());

    return Scaffold(
      appBar: enTete(context, titre: 'Nouveau produit'),
      body: Form(
        key: _cleFormulaire,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _champ(_nom, 'Nom du produit', Icons.shopping_bag),
              DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: Icon(Icons.category),
                ),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                  const DropdownMenuItem(
                    value: _nouvelle,
                    child: Text('+ Nouvelle catégorie'),
                  ),
                ],
                validator: (c) => c == null ? 'Choisissez une catégorie' : null,
                onChanged: (c) => setState(() => _categorie = c),
              ),
              const SizedBox(height: 16),
              if (_categorie == _nouvelle)
                _champ(
                  _nouvelleCategorie,
                  'Nom de la nouvelle catégorie',
                  Icons.new_label,
                ),
              _champ(_marche, 'Marché / magasin', Icons.place),
              _champ(_unite, 'Unité (kg, litre, pièce…)', Icons.straighten),
              TextFormField(
                controller: _prix,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Prix moyen par unité (DT)',
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: validerNombre,
              ),
              const SizedBox(height: 24),
              if (erreur != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    erreur,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                icon: const Icon(Icons.save),
                label: Text(
                  _envoi ? 'Enregistrement…' : 'Enregistrer le produit',
                ),
                onPressed: _envoi ? null : _enregistrer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
