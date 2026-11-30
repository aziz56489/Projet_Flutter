import 'package:flutter_test/flutter_test.dart';
import 'package:marcheetbudget/data/donnees_fictives.dart';
import 'package:marcheetbudget/providers/panier_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('le panier et le budget sont retrouvés au redémarrage', () async {
    final panier = PanierModel();
    await panier.charger();
    await panier.ajouter(panierFictif.first);
    await panier.ajouter(panierFictif.last);
    await panier.supprimer(panierFictif.last);
    await panier.definirBudget(60);
    SharedPreferences.resetStatic();

    final relance = PanierModel();
    await relance.charger();
    expect(relance.lignes.single.produit, panierFictif.first.produit);
    expect(relance.total, panier.total);
    expect(relance.budget, 60);
  });

  test('un ajout pendant le chargement ne perd pas le panier', () async {
    final avant = PanierModel();
    await avant.charger();
    await avant.ajouter(panierFictif.first);
    SharedPreferences.resetStatic();

    final panier = PanierModel();
    final chargement = panier.charger();
    await panier.ajouter(panierFictif.last);
    await chargement;
    SharedPreferences.resetStatic();

    final relance = PanierModel();
    await relance.charger();
    expect(relance.lignes.length, 2);
  });

  test('un panier illisible est ignoré', () async {
    SharedPreferences.setMockInitialValues({
      'panier_lignes': ['cassé'],
    });
    final panier = PanierModel();
    await panier.charger();
    expect(panier.lignes, isEmpty);
  });
}
