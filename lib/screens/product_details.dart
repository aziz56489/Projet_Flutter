import 'package:flutter/material.dart';

import '../models/produit.dart';
import 'purchase_form_screen.dart';

/// Écran détail : affiche le produit reçu dans le constructeur.
class ProductDetailsScreen extends StatelessWidget {
  final Produit produit;

  const ProductDetailsScreen({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(produit.nom)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            child: Text(produit.nom[0], style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(height: 12),
          Text(
            produit.prixAffiche,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Catégorie'),
                  subtitle: Text(produit.categorie),
                ),
                ListTile(
                  leading: const Icon(Icons.place),
                  title: const Text('Marché'),
                  subtitle: Text(produit.marche),
                ),
                ListTile(
                  leading: const Icon(Icons.straighten),
                  title: const Text('Unité'),
                  subtitle: Text(produit.unite),
                ),
                ListTile(
                  leading: const Icon(Icons.update),
                  title: const Text('Dernière mise à jour'),
                  subtitle: Text(produit.dateMaj),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Acheter ce produit'),
            // On transmet le même produit au formulaire.
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PurchaseFormScreen(produit: produit),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
