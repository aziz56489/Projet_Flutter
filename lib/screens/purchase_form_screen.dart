import 'package:flutter/material.dart';

import '../data/donnees_fictives.dart';
import '../models/produit.dart';

/// Écran formulaire : enregistrer un achat.
/// La validation des champs (EF3) sera ajoutée au jalon J2.
class PurchaseFormScreen extends StatefulWidget {
  /// Produit pré-sélectionné (quand on vient de l'écran détail), sinon null.
  final Produit? produit;

  const PurchaseFormScreen({super.key, this.produit});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  Produit? _produitChoisi;

  @override
  void initState() {
    super.initState();
    _produitChoisi = widget.produit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvel achat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Produit>(
            initialValue: _produitChoisi,
            decoration: const InputDecoration(
              labelText: 'Produit',
              prefixIcon: Icon(Icons.shopping_bag),
            ),
            items: {?widget.produit, ...produitsFictifs}
                .map((p) => DropdownMenuItem(value: p, child: Text(p.nom)))
                .toList(),
            onChanged: (p) => setState(() => _produitChoisi = p),
          ),
          const SizedBox(height: 16),
          const TextField(
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Quantité',
              prefixIcon: Icon(Icons.scale),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Prix payé (DT)',
              prefixIcon: const Icon(Icons.payments),
              helperText: _produitChoisi == null
                  ? null
                  : 'Prix moyen : ${_produitChoisi!.prixAffiche}',
            ),
          ),
          const SizedBox(height: 16),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Marché / magasin',
              prefixIcon: Icon(Icons.place),
            ),
          ),
          const SizedBox(height: 16),
          const TextField(
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Remarque (facultatif)',
              prefixIcon: Icon(Icons.notes),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: const Text("Enregistrer l'achat"),
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Achat enregistré')));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
