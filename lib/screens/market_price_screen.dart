import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produit.dart';
import '../providers/produits_model.dart';
import '../widgets/en_tete.dart';
import '../widgets/etat_chargement.dart';
import '../widgets/filtre_categories.dart';
import '../widgets/photo_produit.dart';
import 'detail_screen.dart';
import 'product_form_screen.dart';

/// Écran liste : tous les produits avec leur prix moyen.
class MarketPriceScreen extends StatelessWidget {
  const MarketPriceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<ProduitsModel>();
    final List<Produit> produits = etat.produitsFiltres;

    return Scaffold(
      appBar: enTete(
        context,
        titre: 'Prix du marché',
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: etat.chargement ? null : etat.charger,
          ),
        ],
      ),
      body: produits.isEmpty
          ? EtatChargement(etat: etat)
          : Column(
              children: [
                FiltreCategories(etat: etat),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: produits.length,
                    itemBuilder: (context, index) {
                      final Produit p = produits[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: PhotoProduit(
                            produit: p,
                            largeur: 56,
                            hauteur: 56,
                          ),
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
                              builder: (_) => DetailScreen(produit: p),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau produit'),
        onPressed: () => ouvrirFormulaireProduit(context),
      ),
    );
  }
}
