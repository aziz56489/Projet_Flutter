import 'package:flutter/material.dart';

import '../data/donnees_fictives.dart';
import '../models/ligne_panier.dart';
import 'product_details.dart';
import 'purchase_form_screen.dart';

/// Écran panier : liste des achats et total dépensé.
class BasketScreen extends StatelessWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<LignePanier> lignes = panierFictif;
    final double total = lignes.fold(0, (somme, l) => somme + l.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: lignes.length,
              itemBuilder: (context, index) {
                final LignePanier l = lignes[index];
                return ListTile(
                  leading: const Icon(Icons.shopping_basket),
                  title: Text(l.produit.nom),
                  subtitle: Text('${l.quantite} × ${l.produit.prixAffiche}'),
                  trailing: Text('${l.total.toStringAsFixed(3)} DT'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(produit: l.produit),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              'Total : ${total.toStringAsFixed(3)} DT',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nouvel achat',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PurchaseFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
