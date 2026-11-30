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

/// Lance l'application, remplit le formulaire et renvoie les produits reçus
/// par le faux serveur.
Future<List<Map<String, dynamic>>> _ajouterFraises(
  WidgetTester tester, {
  http.Response? refus,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final produits = <Map<String, dynamic>>[];
  final client = MockClient((requete) async {
    if (requete.method == 'POST') {
      if (refus != null) return refus;
      final recu = jsonDecode(requete.body) as Map<String, dynamic>;
      expect(recu.containsKey('id'), isFalse);
      produits.add({...recu, 'id': 19});
      return http.Response.bytes(utf8.encode(jsonEncode(produits.last)), 201);
    }
    return http.Response.bytes(utf8.encode(jsonEncode(produits)), 200);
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
  await tester.tap(find.byTooltip('Nouveau produit'));
  await tester.pumpAndSettle();

  // Formulaire vide : rien n'est envoyé.
  await tester.tap(find.text('Enregistrer le produit'));
  await tester.pumpAndSettle();
  expect(find.text('Champ obligatoire'), findsWidgets);
  expect(produits, isEmpty);

  Finder champ(String libelle) => find.widgetWithText(TextFormField, libelle);
  await tester.enterText(champ('Nom du produit'), 'Fraises');
  await tester.enterText(champ('Marché / magasin'), 'Marché de Menzel Jemil');
  await tester.enterText(champ('Prix moyen par unité (DT)'), '6,5');
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Fruits et légumes').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Enregistrer le produit'));
  await tester.pumpAndSettle();
  return produits;
}

void main() {
  testWidgets('un produit ajouté est envoyé puis affiché', (tester) async {
    final produits = await _ajouterFraises(tester);
    expect(produits.single['nom'], 'Fraises');
    expect(produits.single['prix_moyen_tnd'], 6.5);
    expect(find.text('6.500 DT / kg'), findsOneWidget);
    expect(find.text('Fraises ajouté aux produits'), findsOneWidget);
  });

  testWidgets('refus du serveur : le message et la saisie restent', (
    tester,
  ) async {
    await _ajouterFraises(
      tester,
      refus: http.Response('{"erreur": "Produit en double."}', 409),
    );
    expect(find.text('Produit en double.'), findsOneWidget);
    expect(find.text('Fraises'), findsOneWidget);
    expect(find.text('Enregistrer le produit'), findsOneWidget);
  });
}
