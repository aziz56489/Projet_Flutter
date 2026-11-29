import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ligne_panier.dart';
import '../providers/panier_model.dart';
import '../widgets/en_tete.dart';
import '../widgets/photo_produit.dart';
import 'detail_screen.dart';
import 'purchase_form_screen.dart';

/// Écran panier : liste des achats et total dépensé.
class BasketScreen extends StatelessWidget {
  const BasketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final panier = context.watch<PanierModel>();
    final List<LignePanier> lignes = panier.lignes;

    return Scaffold(
      appBar: enTete(context, titre: 'Mon panier'),
      body: lignes.isEmpty
          ? const Center(child: Text('Votre panier est vide.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: lignes.length,
              itemBuilder: (context, index) {
                final LignePanier l = lignes[index];
                return ListTile(
                  leading: PhotoProduit(
                    produit: l.produit,
                    largeur: 56,
                    hauteur: 56,
                  ),
                  title: Text(l.produit.nom),
                  subtitle: Text(
                    [
                      '${l.quantite} × ${l.prixPaye.toStringAsFixed(3)} DT / ${l.produit.unite}',
                      l.marche,
                      if (l.remarque.isNotEmpty) l.remarque,
                    ].join('\n'),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${l.total.toStringAsFixed(3)} DT'),
                      IconButton(
                        tooltip: 'Supprimer',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => panier.supprimer(l),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailScreen(produit: l.produit),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: ColoredBox(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total : ${panier.total.toStringAsFixed(3)} DT',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nouvel achat',
        onPressed: () => ouvrirFormulaire(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
