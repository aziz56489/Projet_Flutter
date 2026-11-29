import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marcheetbudget/providers/produits_model.dart';
import 'package:marcheetbudget/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _corps = jsonEncode([
  {
    'id': '1',
    'nom': 'Tomates',
    'categorie': 'Légumes',
    'marche': 'Bizerte',
    'unite': 'kg',
    'prix_moyen_tnd': 2.5,
    'date_maj': '2026-11-10',
  },
]);

ProduitsModel _modele({required bool enLigne}) {
  final model = ProduitsModel(
    ApiService(
      client: MockClient(
        (_) async => enLigne
            ? http.Response.bytes(utf8.encode(_corps), 200)
            : throw http.ClientException('serveur éteint'),
      ),
    ),
  );
  addTearDown(model.dispose);
  return model;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('en ligne : données de l\'API, enregistrées dans le cache', () async {
    final model = _modele(enLigne: true);
    await model.charger();
    expect(model.depuisCache, isFalse);
    expect(model.erreur, isNull);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('cache_produits'), contains('Tomates'));
  });

  test('hors ligne : données chargées depuis le cache', () async {
    await _modele(enLigne: true).charger();
    SharedPreferences.resetStatic();

    final model = _modele(enLigne: false);
    await model.charger();
    expect(model.produits.single.nom, 'Tomates');
    expect(model.depuisCache, isTrue);
    expect(model.erreur, isNotNull);
  });

  test('hors ligne sans cache : erreur et aucun produit', () async {
    final model = _modele(enLigne: false);
    await model.charger();
    expect(model.produits, isEmpty);
    expect(model.depuisCache, isFalse);
    expect(model.erreur, isNotNull);
  });

  test('retour en ligne : les données ne viennent plus du cache', () async {
    await _modele(enLigne: true).charger();
    final model = _modele(enLigne: true);
    await model.charger();
    expect(model.depuisCache, isFalse);
  });

  test('un cache du mauvais type est ignoré', () async {
    SharedPreferences.setMockInitialValues({'cache_produits': 42});
    final model = _modele(enLigne: false);
    await model.charger();
    expect(model.produits, isEmpty);
    expect(model.depuisCache, isFalse);
  });
}
