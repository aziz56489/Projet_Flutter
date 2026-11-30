import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marcheetbudget/config/api_config.dart';
import 'package:marcheetbudget/main.dart';
import 'package:marcheetbudget/providers/panier_model.dart';
import 'package:marcheetbudget/providers/produits_model.dart';
import 'package:marcheetbudget/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Le vrai fichier de l'API, servi par un faux client HTTP.
final _json = utf8.encode(
  jsonEncode(jsonDecode(File('api/db.json').readAsStringSync())['produits']),
);

Future<void> lancer(
  WidgetTester tester, {
  Future<http.Response> Function()? reponse,
}) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = MockClient(
    (_) => reponse?.call() ?? Future.value(http.Response.bytes(_json, 200)),
  );
  await tester.pumpWidget(
    MultiProvider(
      key: UniqueKey(), // force un redémarrage complet de l'application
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
}

Future<void> toucher(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('API : chargement, puis accueil et détail', (tester) async {
    final attente = Completer<http.Response>();
    await lancer(tester, reponse: () => attente.future);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    attente.complete(http.Response.bytes(_json, 200));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cloud_off), findsNothing);
    await toucher(tester, find.text('Tomates'));
    expect(find.text('Marché central de Bizerte'), findsOneWidget);
  });

  testWidgets('Lancement hors connexion, puis réessayer', (tester) async {
    var enPanne = true;
    await lancer(
      tester,
      reponse: () async => enPanne
          ? throw http.ClientException('hors ligne')
          : http.Response.bytes(_json, 200),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hors connexion'), findsOneWidget);
    expect(find.textContaining('cache'), findsNothing);
    enPanne = false;
    await toucher(tester, find.text('Réessayer'));
    expect(find.text('Tomates'), findsOneWidget);
  });

  testWidgets('Relancé hors connexion : les produits viennent du cache', (
    tester,
  ) async {
    await lancer(tester);
    await tester.pumpAndSettle();
    SharedPreferences.resetStatic();
    await lancer(
      tester,
      reponse: () async => throw http.ClientException('hors ligne'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tomates'), findsOneWidget);
    expect(find.text('Hors connexion · données en cache'), findsOneWidget);
  });

  testWidgets('Un cache illisible est ignoré', (tester) async {
    SharedPreferences.setMockInitialValues({'cache_produits': 'cassé'});
    await lancer(tester);
    await tester.pumpAndSettle();
    expect(find.text('Tomates'), findsOneWidget);
  });

  test('Chaque produit de départ a une photo', () {
    for (final p in jsonDecode(utf8.decode(_json)) as List) {
      // Les produits ajoutés dans l'application n'ont pas de photo.
      if (int.parse('${p['id']}') > 18) continue;
      expect(
        File('assets/images/${p['id']}.jpg').existsSync(),
        isTrue,
        reason: p['nom'] as String,
      );
    }
  });

  test('API : les produits sont lus sur /produits', () async {
    Uri? url;
    final api = ApiService(
      client: MockClient((r) async {
        url = r.url;
        return http.Response.bytes(_json, 200);
      }),
    );
    await api.chargerProduits();
    expect(url.toString(), '${ApiConfig.baseUrl}/produits');
  });

  test('API : json-server renvoie des id en texte', () async {
    final produits = (jsonDecode(utf8.decode(_json)) as List)
        .map((p) => {...p as Map, 'id': '${p['id']}'})
        .toList();
    final api = ApiService(
      client: MockClient(
        (_) async =>
            http.Response.bytes(utf8.encode(jsonEncode(produits)), 200),
      ),
    );
    expect((await api.chargerProduits()).first.id, 1);
  });

  test('API : réponse invalide → ApiException', () async {
    for (final r in [
      http.Response('', 500),
      http.Response('<html>', 200),
      http.Response('[{"id": "x"}]', 200),
    ]) {
      final api = ApiService(client: MockClient((_) async => r));
      await expectLater(api.chargerProduits(), throwsA(isA<ApiException>()));
    }
  });
}
