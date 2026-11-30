import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marcheetbudget/main.dart';
import 'package:marcheetbudget/providers/panier_model.dart';
import 'package:marcheetbudget/providers/produits_model.dart';
import 'package:marcheetbudget/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _produit(int id, String nom, String categorie) => {
  'id': id,
  'nom': nom,
  'categorie': categorie,
  'marche': 'Marché central de Bizerte',
  'unite': 'kg',
  'prix_moyen_tnd': 2.5,
  'date_maj': '2026-11-10',
};

/// Lance l'application et renvoie les produits du faux serveur.
Future<List<Map<String, dynamic>>> _lancer(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final produits = [
    _produit(1, 'Tomates', 'Fruits et légumes'),
    _produit(16, 'Semoule fine', 'Épicerie'),
  ];
  final client = MockClient((requete) async {
    final ajout = requete.method == 'POST';
    if (ajout) {
      produits.add({
        ...jsonDecode(requete.body) as Map<String, dynamic>,
        'id': 19,
      });
    }
    return http.Response.bytes(
      utf8.encode(jsonEncode(ajout ? produits.last : produits)),
      ajout ? 201 : 200,
    );
  });
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ProduitsModel(ApiService(client: client))..charger(),
        ),
        ChangeNotifierProvider(create: (_) => PanierModel()..charger()),
      ],
      child: const MarcheEtBudgetApp(),
    ),
  );
  await tester.pumpAndSettle();
  return produits;
}

Finder _puce(String categorie) => find.widgetWithText(ChoiceChip, categorie);

Future<void> _toucher(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _ajouterAvecNouvelleCategorie(
  WidgetTester tester,
  String categorie,
) async {
  Finder champ(String libelle) => find.widgetWithText(TextFormField, libelle);
  await _toucher(tester, find.byTooltip('Nouveau produit'));
  await tester.enterText(champ('Nom du produit'), 'Jus');
  await tester.enterText(champ('Marché / magasin'), 'Monoprix');
  await tester.enterText(champ('Prix moyen par unité (DT)'), '3');
  await _toucher(tester, find.byType(DropdownButtonFormField<String>));
  await _toucher(tester, find.text('+ Nouvelle catégorie').last);

  // Le nom de la nouvelle catégorie est obligatoire.
  await _toucher(tester, find.text('Enregistrer le produit'));
  expect(find.text('Champ obligatoire'), findsOneWidget);

  await tester.enterText(champ('Nom de la nouvelle catégorie'), categorie);
  await _toucher(tester, find.text('Enregistrer le produit'));
}

void main() {
  testWidgets('le filtre agit sur l\'accueil et la liste des prix', (
    tester,
  ) async {
    await _lancer(tester);
    expect(find.text('Tomates'), findsOneWidget);

    await _toucher(tester, _puce('Épicerie'));
    expect(find.text('Tomates'), findsNothing);
    expect(find.text('Semoule fine'), findsOneWidget);

    await _toucher(tester, find.byTooltip('Liste des prix'));
    expect(find.text('Tomates'), findsNothing);

    await _toucher(tester, _puce('Toutes'));
    expect(find.text('Tomates'), findsOneWidget);
  });

  testWidgets('une nouvelle catégorie est enregistrée avec le produit', (
    tester,
  ) async {
    final produits = await _lancer(tester);
    await _toucher(tester, _puce('Épicerie'));
    await _ajouterAvecNouvelleCategorie(tester, 'Boissons');

    expect(produits.last['categorie'], 'Boissons');
    // Le filtre « Épicerie » est levé pour montrer le nouveau produit.
    expect(find.text('Jus'), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'Boissons', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('une catégorie déjà existante n\'est pas créée deux fois', (
    tester,
  ) async {
    final produits = await _lancer(tester);
    await _ajouterAvecNouvelleCategorie(tester, '  épicerie ');
    expect(produits.last['categorie'], 'Épicerie');
  });
}
