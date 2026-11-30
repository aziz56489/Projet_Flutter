import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ligne_panier.dart';

class PanierModel extends ChangeNotifier {
  static const _cle = 'panier_lignes';
  static const _cleBudget = 'budget';

  final List<LignePanier> _lignes = [];
  double? _budget;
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

  Future<void> _lire() async {
    final prefs = await SharedPreferences.getInstance();
    _budget ??= prefs.getDouble(_cleBudget);
    try {
      final textes = prefs.getStringList(_cle) ?? <String>[];
      final lues = textes
          .map(
            (t) => LignePanier.fromJson(jsonDecode(t) as Map<String, dynamic>),
          )
          .toList();
      _lignes.insertAll(0, lues);
    } catch (e) {
      debugPrint('Panier sauvegardé illisible : $e');
    }
    notifyListeners();
  }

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

  Future<void> _sauvegarder() async {
    await charger(); // ne pas écraser un panier pas encore lu
    final prefs = await SharedPreferences.getInstance();
    final textes = _lignes.map((l) => jsonEncode(l.toJson())).toList();
    await prefs.setStringList(_cle, textes);
    final budget = _budget;
    if (budget != null) await prefs.setDouble(_cleBudget, budget);
  }
}
