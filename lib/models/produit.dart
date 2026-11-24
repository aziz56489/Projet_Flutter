/// Un produit relevé sur un marché, avec son prix moyen.
class Produit {
  final int id;
  final String nom;
  final String categorie;
  final String marche;
  final String unite;
  final double prixMoyen; // en dinars tunisiens (TND)
  final String dateMaj; // date de la dernière mise à jour du prix

  const Produit({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.marche,
    required this.unite,
    required this.prixMoyen,
    required this.dateMaj,
  });

  /// Prix formaté, ex. : "2.500 DT / kg"
  String get prixAffiche => '${prixMoyen.toStringAsFixed(3)} DT / $unite';
}
