# Journal IA

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** compléter le projet à partir de la grille de notation (TP3 à TP7).

**Code généré par l'IA :**

- `lib/services/api_service.dart` : lecture de l'API et erreurs ;
- `lib/providers/` : `ProduitsProvider` et `PanierProvider` (avec sauvegarde) ;
- `lib/widgets/etat_chargement.dart` : chargement, erreur, « Réessayer » ;
- `lib/models/` : `fromJson` / `toJson`, prix payé, marché et remarque ;
- `lib/screens/` : formulaire validé et résultat renvoyé par `pop`, panier et accueil reliés au provider, liste reliée à l'API ;
- `test/widget_test.dart` : 6 tests ;
- `README.md` et cette entrée du journal.

**Suppression :** `lib/data/donnees_fictives.dart`, remplacé par l'API.

**Problèmes rencontrés :** NDK Android incomplet (construction de l'APK impossible) ; permission INTERNET absente du manifeste de release ; lien de capture cassé dans le README.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** barre de navigation en bas, produits sur l'accueil, une photo par produit, preuve visible de l'absence de connexion à l'API.

**Code généré par l'IA :** `main_screen.dart`, `home_screen.dart` (réécrit), `bandeau_connexion.dart`, `photo_produit.dart`, vérification de l'API toutes les 30 s, 18 photos de Wikimedia Commons et leurs crédits, tests.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** remplacer l'onglet « Prix » par un dashboard : statistiques des achats, budget défini par l'utilisateur, chaque achat déduit du budget et affiché.

**Code généré par l'IA :** `dashboard_screen.dart`, `dialogue_budget.dart`, budget et totaux par catégorie dans `PanierProvider`, date d'achat, tests.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** enregistrer chaque action de l'utilisateur dans `produit.json` (choix : sur le téléphone et sur un serveur du PC, avec historique).

**Code généré par l'IA :** `stockage_service.dart`, `serveur_service.dart`, `action_utilisateur.dart`, `historique_screen.dart`, `server/serveur.js`, `PanierProvider` réécrit, tests.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** page blanche sur le web.

**Cause :** `path_provider` n'existe pas dans un navigateur (erreur introduite par l'IA à l'étape précédente).

**Code généré par l'IA :** `support.dart`, `support_fichier.dart`, `support_web.dart`, CORS dans `serveur.js`, test.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** annuler l'enregistrement dans `produit.json`.

**Fait par l'IA :** retour à `shared_preferences` pour le panier et le budget ; suppression du serveur, de l'historique et des fichiers de stockage des deux entrées précédentes.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** donner au projet la même structure que notre projet du TP3 au TP6.

**Fait par l'IA :** `config/api_config.dart`, providers renommés en `*_model.dart`, `product_details.dart` renommé en `detail_screen.dart`, `main_screen.dart` fusionné dans `home_screen.dart`, widgets extraits des écrans, `captures/` renommé en `screenshots/`, deux fichiers de tests ajoutés.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** dans l'en-tête, une icône et un court message quand `produit.json` est inaccessible et que le cache est utilisé.

**Fait par l'IA :** `en_tete.dart` (remplace `bandeau_connexion.dart`), cache des produits dans `ProduitsModel` avec `shared_preferences`, tests.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** le message hors connexion n'apparaît pas.

**Cause :** le navigateur répondait avec sa copie (5 minutes) sans appeler le réseau.

**Fait par l'IA :** URL différente à chaque requête dans `api_config.dart`, test.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** utiliser `SharedPreferences` dans les providers.

**Fait par l'IA :** `PanierModel` et `ProduitsModel` appellent eux-mêmes `SharedPreferences.getInstance()` (`charger`, `_sauvegarder`), providers déclarés dans `main()` comme au TP6, test ajouté.

**Relu, compris ou modifié par nous :** _à compléter par les membres_

**Aussi :** `api_config.dart` ayant été remplacé par nous par la configuration json-server du TP3, l'IA a raccordé `ApiService` à `/produits` et créé `api/db.json`.

## 29/11/2026 — Claude Code (modèle Claude Opus 5.5)

**Demande :** supprimer les fichiers inutiles et charger les données depuis le cache avec `SharedPreferences`.

**Fait par l'IA :** `_chargerDepuisCache`, `_enregistrerCache` et `depuisCache` dans `ProduitsModel`, tests du cache ; suppression de `api/produit.json` (remplacé par `db.json`) et du dossier vide `lib/data`.

**Relu, compris ou modifié par nous :** _à compléter par les membres_
