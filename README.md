# Marché & Budget

Application Flutter pour suivre les prix moyens des produits sur les marchés de Bizerte et gérer son budget courses.

## Jalon J1

### Structure du code

```
lib/
├── main.dart                     // MaterialApp, thème, écran d'accueil
├── models/
│   ├── produit.dart              // classe modèle Produit
│   └── ligne_panier.dart         // ligne du panier (produit + quantité)
├── data/
│   ├── donnees_fictives.dart     // List<Produit> de 10 produits + panier d'exemple
│   └── produit.json              // données prévues pour le J2
└── screens/
    ├── home_screen.dart          // Accueil
    ├── market_price_screen.dart  // Liste des prix
    ├── product_details.dart      // Détail d'un produit
    ├── purchase_form_screen.dart // Formulaire « Nouvel achat »
    └── basket_screen.dart        // Panier
```

### Captures d'écran

| Accueil | Liste des prix | Détail | Formulaire | Panier |
|---|---|---|---|---|
| ![Accueil](captures/accueil.png) | ![Liste](captures/liste.png) | ![Détail](captures/detail.png) | ![Formulaire](captures/formulaire.png) | ![Panier](captures/panier.png) |

### Schéma de navigation

- Accueil → Prix du marché → Détail (produit touché) → Formulaire (produit pré-sélectionné)
- Accueil → Mon panier → Détail (produit du panier)
- Accueil → Mon panier → Formulaire (bouton +)
- Accueil → Nouvel achat (Formulaire)

### Répartition du travail

| Membre | Écrans / fichiers |
|---|---|
| Bannour | /screens |
| Sta | /models et /data |
