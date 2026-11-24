import 'package:flutter/material.dart';

import '../data/donnees_fictives.dart';
import '../models/produit.dart';
import 'product_details.dart';

/// Écran liste : tous les produits avec leur prix moyen.
class MarketPriceScreen extends StatelessWidget {
  const MarketPriceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Produit> produits = produitsFictifs;

    return Scaffold(
      appBar: AppBar(title: const Text('Prix du marché')),
      body: ListView.builder(
        itemCount: produits.length,
        itemBuilder: (context, index) {
          final Produit p = produits[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text(p.nom[0])),
              title: Text(p.nom),
              subtitle: Text('${p.categorie} · ${p.marche}'),
              trailing: Text(
                p.prixAffiche,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              // On envoie le produit touché à l'écran de détail.
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(produit: p),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
