import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ligne_panier.dart';
import '../models/produit.dart';
import '../providers/panier_model.dart';
import '../providers/produits_model.dart';
import '../widgets/en_tete.dart';
import '../widgets/etat_chargement.dart';

Future<void> ouvrirFormulaire(BuildContext context, {Produit? produit}) async {
  final achat = await Navigator.push<LignePanier>(
    context,
    MaterialPageRoute(builder: (_) => PurchaseFormScreen(produit: produit)),
  );
  if (achat == null || !context.mounted) return;
  final panier = context.read<PanierModel>();
  panier.ajouter(achat);
  final reste = panier.reste;
  final suite = reste == null
      ? ''
      : reste < 0
      ? '. Budget dépassé de ${(-reste).toStringAsFixed(3)} DT'
      : '. Reste ${reste.toStringAsFixed(3)} DT';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${achat.produit.nom} ajouté au panier$suite')),
  );
}

double? lireNombre(String? texte) {
  final n = double.tryParse((texte ?? '').trim().replaceAll(',', '.'));
  return n != null && n.isFinite ? n : null;
}

String? validerNombre(String? texte) {
  if (texte == null || texte.trim().isEmpty) return 'Champ obligatoire';
  final n = lireNombre(texte);
  if (n == null) return 'Entrez un nombre valide';
  if (n <= 0) return 'La valeur doit être supérieure à 0';
  return null;
}

class PurchaseFormScreen extends StatefulWidget {
  final Produit? produit;

  const PurchaseFormScreen({super.key, this.produit});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final _cleFormulaire = GlobalKey<FormState>();
  final _quantite = TextEditingController();
  final _prix = TextEditingController();
  final _marche = TextEditingController();
  final _remarque = TextEditingController();
  Produit? _produitChoisi;

  @override
  void initState() {
    super.initState();
    _choisir(widget.produit);
  }

  @override
  void dispose() {
    _quantite.dispose();
    _prix.dispose();
    _marche.dispose();
    _remarque.dispose();
    super.dispose();
  }

  void _choisir(Produit? p) {
    _produitChoisi = p;
    if (p == null) return;
    _prix.text = p.prixMoyen.toStringAsFixed(3);
    _marche.text = p.marche;
  }

  void _enregistrer() {
    if (!_cleFormulaire.currentState!.validate()) return;
    Navigator.pop(
      context,
      LignePanier(
        produit: _produitChoisi!,
        quantite: lireNombre(_quantite.text)!,
        prixPaye: lireNombre(_prix.text)!,
        marche: _marche.text.trim(),
        remarque: _remarque.text.trim(),
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<ProduitsModel>();
    final choisi = _produitChoisi;
    final produits = {?choisi, ...etat.produits}.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    return Scaffold(
      appBar: enTete(context, titre: 'Nouvel achat'),
      body: produits.isEmpty
          ? EtatChargement(etat: etat)
          : Form(
              key: _cleFormulaire,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<Produit>(
                      initialValue: choisi,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Produit',
                        prefixIcon: Icon(Icons.shopping_bag),
                      ),
                      items: produits
                          .map(
                            (p) =>
                                DropdownMenuItem(value: p, child: Text(p.nom)),
                          )
                          .toList(),
                      validator: (p) =>
                          p == null ? 'Choisissez un produit' : null,
                      onChanged: (p) => setState(() => _choisir(p)),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantite,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Quantité',
                        prefixIcon: const Icon(Icons.scale),
                        suffixText: choisi?.unite,
                      ),
                      validator: validerNombre,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _prix,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Prix payé par unité (DT)',
                        prefixIcon: const Icon(Icons.payments),
                        helperText: choisi == null
                            ? null
                            : 'Prix moyen : ${choisi.prixAffiche}',
                      ),
                      validator: validerNombre,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _marche,
                      decoration: const InputDecoration(
                        labelText: 'Marché / magasin',
                        prefixIcon: Icon(Icons.place),
                      ),
                      validator: (t) => t == null || t.trim().isEmpty
                          ? 'Champ obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _remarque,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Remarque (facultatif)',
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Enregistrer l'achat"),
                      onPressed: _enregistrer,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
