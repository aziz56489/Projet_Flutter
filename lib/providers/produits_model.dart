import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/produit.dart';
import '../services/api_service.dart';

class ProduitsModel extends ChangeNotifier {
  static const _intervalle = Duration(seconds: 30);

  final ApiService _api;

  late final Timer _verification;

  ProduitsModel(this._api) {
    _verification = Timer.periodic(_intervalle, (_) => charger());
  }

  List<Produit> _produits = [];
  bool _chargement = false;
  bool _ferme = false;
  Future<void>? _enCours;
  String? _erreur;
  String? _categorie;

  List<Produit> get produits => List.unmodifiable(_produits);

  /// Les catégories présentes dans les produits, sans doublon.
  List<String> get categories =>
      {for (final p in _produits) p.categorie}.toList();

  /// Catégorie du filtre ; null = toutes.
  String? get categorie => categories.contains(_categorie) ? _categorie : null;

  List<Produit> get produitsFiltres {
    final choisie = categorie;
    return [
      for (final p in _produits)
        if (choisie == null || p.categorie == choisie) p,
    ];
  }

  void filtrer(String? categorie) {
    _categorie = categorie;
    notifyListeners();
  }

  bool get chargement => _chargement;
  bool get depuisCache => _api.depuisCache;
  String? get erreur => _erreur;

  Future<void> charger() =>
      _enCours ??= _charger().whenComplete(() => _enCours = null);

  Future<void> ajouter(Produit produit) async {
    await _api.ajouterProduit(produit);
    // Le filtre ne doit pas cacher le produit qu'on vient d'ajouter.
    if (_categorie != produit.categorie) _categorie = null;
    // Un chargement déjà lancé peut ne pas contenir le nouveau produit.
    await _enCours;
    if (!_ferme) await charger();
  }

  Future<void> _charger() async {
    _chargement = true;
    notifyListeners();

    try {
      _produits = await _api.chargerProduits();
      _erreur = null;
    } on ApiException catch (e) {
      _erreur = e.message;
    } finally {
      _chargement = false;
      if (!_ferme) notifyListeners();
    }
  }

  @override
  void dispose() {
    _ferme = true;
    _verification.cancel();
    super.dispose();
  }
}
