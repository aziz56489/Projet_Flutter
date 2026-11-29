import 'produit.dart';

/// Un achat du panier : produit, quantité et prix réellement payé.
class LignePanier {
  final Produit produit;
  final double quantite;
  final double prixPaye;
  final String marche;
  final String remarque;
  final DateTime? date;

  const LignePanier({
    required this.produit,
    required this.quantite,
    required this.prixPaye,
    required this.marche,
    this.remarque = '',
    this.date,
  });

  factory LignePanier.fromJson(Map<String, dynamic> json) => LignePanier(
    produit: Produit.fromJson(json['produit'] as Map<String, dynamic>),
    quantite: (json['quantite'] as num).toDouble(),
    prixPaye: (json['prix_paye'] as num).toDouble(),
    marche: json['marche'] as String,
    remarque: json['remarque'] as String? ?? '',
    date: DateTime.tryParse(json['date'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'produit': produit.toJson(),
    'quantite': quantite,
    'prix_paye': prixPaye,
    'marche': marche,
    'remarque': remarque,
    'date': date?.toIso8601String(),
  };

  double get total => prixPaye * quantite;
}
