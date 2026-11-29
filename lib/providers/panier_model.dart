import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ligne_panier.dart';

class PanierModel extends ChangeNotifier {
  static const _cle = 'panier';
  static const _cleBudget = 'budget';

  final List<LignePanier> _lignes = [];
  double? _budget;
  bool _ferme = false;
  Future<void>? _lecture;

  List<LignePanier> get lignes => List.unmodifiable(_lignes);
  double get total => _lignes.fold(0, (somme, l) => somme + l.total);

  double? get budget => _budget;

  double? get reste {
    final budget = _budget;
    return budget == null ? null : budget - total;
  }

  Map<String, double> get depensesParCategorie {
    final totaux = <String, double>{};
    for (final l in _lignes) {
      totaux.update(
        l.produit.categorie,
        (t) => t + l.total,
        ifAbsent: () => l.total,
      );
    }
    return totaux;
  }

  Future<void> charger() => _lecture ??= _lire();

  Future<void> definirBudget(double montant) {
    _budget = montant;
    notifyListeners();
    return _sauvegarder();
  }

  Future<void> ajouter(LignePanier ligne) {
    _lignes.add(ligne);
    notifyListeners();
    return _sauvegarder();
  }

  Future<void> supprimer(LignePanier ligne) {
    _lignes.remove(ligne);
    notifyListeners();
    return _sauvegarder();
  }

  @override
  void dispose() {
    _ferme = true;
    super.dispose();
  }

  Future<void> _lire() async {
    final prefs = await SharedPreferences.getInstance();
    final budget = prefs.get(_cleBudget);
    if (budget is double && budget > 0) _budget ??= budget;

    final texte = prefs.get(_cle);
    if (texte is String) {
      try {
        final lues = (jsonDecode(texte) as List)
            .map((e) => LignePanier.fromJson(e as Map<String, dynamic>))
            .toList();
        _lignes.insertAll(0, lues);
      } on FormatException {
        debugPrint('Panier sauvegardé illisible');
      } on TypeError {
        debugPrint('Panier sauvegardé illisible');
      }
    }
    if (!_ferme) notifyListeners();
  }

  Future<void> _sauvegarder() async {
    await charger();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cle,
      jsonEncode(_lignes.map((l) => l.toJson()).toList()),
    );
    final budget = _budget;
    if (budget != null) await prefs.setDouble(_cleBudget, budget);
  }
}
