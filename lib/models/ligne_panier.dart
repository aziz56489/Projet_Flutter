import 'produit.dart';

/// Une ligne du panier : un produit et la quantité achetée.
class LignePanier {
  final Produit produit;
  final double quantite;

  const LignePanier({required this.produit, required this.quantite});

  double get total => produit.prixMoyen * quantite;
}
