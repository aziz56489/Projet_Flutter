import '../models/ligne_panier.dart';
import '../models/produit.dart';

/// Données fictives du jalon J1 (remplacées par le JSON / l'API au J2).
const List<Produit> produitsFictifs = [
  Produit(
    id: 1,
    nom: 'Tomates',
    categorie: 'Fruits et légumes',
    marche: 'Marché central de Bizerte',
    unite: 'kg',
    prixMoyen: 2.500,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 2,
    nom: 'Pommes de terre',
    categorie: 'Fruits et légumes',
    marche: 'Marché central de Bizerte',
    unite: 'kg',
    prixMoyen: 1.800,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 5,
    nom: 'Oranges',
    categorie: 'Fruits et légumes',
    marche: 'Marché de Menzel Jemil',
    unite: 'kg',
    prixMoyen: 1.200,
    dateMaj: '2026-11-09',
  ),
  Produit(
    id: 7,
    nom: 'Poulet entier',
    categorie: 'Viandes et poissons',
    marche: 'Marché central de Bizerte',
    unite: 'kg',
    prixMoyen: 9.500,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 9,
    nom: 'Sardines',
    categorie: 'Viandes et poissons',
    marche: 'Port de pêche de Bizerte',
    unite: 'kg',
    prixMoyen: 6.500,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 11,
    nom: 'Lait frais',
    categorie: 'Produits laitiers',
    marche: 'Supérette Monoprix Bizerte',
    unite: 'litre',
    prixMoyen: 1.650,
    dateMaj: '2026-11-09',
  ),
  Produit(
    id: 13,
    nom: 'Œufs',
    categorie: 'Produits laitiers',
    marche: 'Marché central de Bizerte',
    unite: 'plaque de 30',
    prixMoyen: 11.000,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 14,
    nom: 'Pain baguette',
    categorie: 'Épicerie',
    marche: 'Boulangerie de quartier',
    unite: 'pièce',
    prixMoyen: 0.300,
    dateMaj: '2026-11-10',
  ),
  Produit(
    id: 15,
    nom: "Huile d'olive",
    categorie: 'Épicerie',
    marche: 'Supérette Monoprix Bizerte',
    unite: 'litre',
    prixMoyen: 16.500,
    dateMaj: '2026-11-09',
  ),
  Produit(
    id: 16,
    nom: 'Semoule fine',
    categorie: 'Épicerie',
    marche: 'Supérette Monoprix Bizerte',
    unite: 'kg',
    prixMoyen: 2.800,
    dateMaj: '2026-11-09',
  ),
];

/// Panier d'exemple affiché sur l'écran Panier (pas de persistance au J1).
final List<LignePanier> panierFictif = [
  _achatFictif(produitsFictifs[0], 2),
  _achatFictif(produitsFictifs[3], 1.5),
  _achatFictif(produitsFictifs[5], 3),
  _achatFictif(produitsFictifs[7], 4),
];

LignePanier _achatFictif(Produit produit, double quantite) => LignePanier(
  produit: produit,
  quantite: quantite,
  prixPaye: produit.prixMoyen,
  marche: produit.marche,
);
