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

  factory Produit.fromJson(Map<String, dynamic> json) => Produit(
    id: int.parse(json['id'].toString()),
    nom: json['nom'] as String,
    categorie: json['categorie'] as String,
    marche: json['marche'] as String,
    unite: json['unite'] as String,
    prixMoyen: (json['prix_moyen_tnd'] as num).toDouble(),
    dateMaj: json['date_maj'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'categorie': categorie,
    'marche': marche,
    'unite': unite,
    'prix_moyen_tnd': prixMoyen,
    'date_maj': dateMaj,
  };

  @override
  bool operator ==(Object other) => other is Produit && other.id == id;

  @override
  int get hashCode => id.hashCode;

  String get photo => 'assets/images/$id.jpg';

  /// Prix formaté, ex. : "2.500 DT / kg"
  String get prixAffiche => '${prixMoyen.toStringAsFixed(3)} DT / $unite';
}
