# Marché & Budget

Application Flutter pour suivre les prix moyens des produits sur les marchés de Bizerte et gérer son budget courses.

## Démarrer l'application

L'API locale fournit les produits depuis `api/db.json`. Dans un terminal, à la
racine du projet, lancez `node api/server.js`, puis dans un autre terminal :

```sh
flutter run
```

L'application utilise `localhost:3000` sur le web et les plateformes de bureau,
et `10.0.2.2:3000` sur l'émulateur Android. Pour un appareil physique, utilisez
l'adresse IP locale de l'ordinateur qui exécute l'API :

```sh
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
```

Remplacez `192.168.1.10` par l'adresse IP de votre ordinateur. Le téléphone et
l'ordinateur doivent être sur le même réseau.

### Ajouter un produit

Depuis l'accueil ou la liste des prix, « Nouveau produit » envoie un
`POST /produits` au serveur, qui l'enregistre dans `api/db.json`. Le serveur
doit être lancé. Un produit ajouté n'a pas de photo.

Le menu « Catégorie » propose « + Nouvelle catégorie » : elle est enregistrée
avec le produit et apparaît ensuite dans le filtre par catégorie.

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
