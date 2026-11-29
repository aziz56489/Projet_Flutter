import 'package:flutter/material.dart';

import '../models/ligne_panier.dart';
import '../screens/detail_screen.dart';
import 'montant.dart';
import 'photo_produit.dart';

class AchatTile extends StatelessWidget {
  final LignePanier achat;

  const AchatTile({super.key, required this.achat});

  @override
  Widget build(BuildContext context) {
    final d = achat.date;
    String deux(int n) => n.toString().padLeft(2, '0');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PhotoProduit(produit: achat.produit, largeur: 48, hauteur: 48),
      title: Text(achat.produit.nom),
      subtitle: Text(
        [
          '${achat.quantite} ${achat.produit.unite}',
          if (d != null) '${deux(d.day)}/${deux(d.month)}/${d.year}',
        ].join(' · '),
      ),
      trailing: Text('− ${formaterMontant(achat.total)}'),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(produit: achat.produit)),
      ),
    );
  }
}
