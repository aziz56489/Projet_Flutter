import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:marcheetbudget/main.dart';

void main() {
  testWidgets('Accueil → Liste → Détail du produit touché', (tester) async {
    await tester.pumpWidget(const MarcheEtBudgetApp());
    expect(find.text('Marché & Budget'), findsOneWidget);

    await tester.tap(find.text('Prix du marché'));
    await tester.pumpAndSettle();
    expect(find.text('Tomates'), findsOneWidget);

    await tester.tap(find.text('Oranges'));
    await tester.pumpAndSettle();
    expect(find.text('Marché de Menzel Jemil'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Prix du marché'), findsOneWidget);
  });

  testWidgets('Le panier et le formulaire sont accessibles', (tester) async {
    await tester.pumpWidget(const MarcheEtBudgetApp());

    await tester.tap(find.text('Mon panier'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Total'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Quantité'), findsOneWidget);
  });
}
