import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:marcheetbudget/models/produit.dart';
import 'package:marcheetbudget/providers/produits_model.dart';
import 'package:marcheetbudget/screens/detail_screen.dart';
import 'package:marcheetbudget/services/api_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('le détail affiche le produit reçu', (tester) async {
    const produit = Produit(
      id: 1,
      nom: 'Tomates',
      categorie: 'Fruits et légumes',
      marche: 'Marché central de Bizerte',
      unite: 'kg',
      prixMoyen: 2.5,
      dateMaj: '2026-11-10',
    );
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProduitsModel(
          ApiService(client: MockClient((_) async => http.Response('[]', 200))),
        ),
        child: const MaterialApp(home: DetailScreen(produit: produit)),
      ),
    );

    expect(find.text('Tomates'), findsOneWidget);
    expect(find.text('2.500 DT / kg'), findsOneWidget);
    expect(find.text('Fruits et légumes'), findsOneWidget);
    expect(find.text('Marché central de Bizerte'), findsOneWidget);
    expect(find.text('Acheter ce produit'), findsOneWidget);
  });
}
