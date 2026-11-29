import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/produit.dart';
import '../services/api_service.dart';

class ProduitsModel extends ChangeNotifier {
  static const _cleCache = 'cache_produits';
  static const _intervalle = Duration(seconds: 30);

  final ApiService _api;

  late final Timer _verification;

  ProduitsModel(this._api) {
    _verification = Timer.periodic(_intervalle, (_) => charger());
  }

  List<Produit> _produits = [];
  bool _chargement = false;
  bool _depuisCache = false;
  bool _ferme = false;
  String? _erreur;

  List<Produit> get produits => List.unmodifiable(_produits);
  bool get chargement => _chargement;
  bool get depuisCache => _depuisCache;
  String? get erreur => _erreur;

  Future<void> charger() async {
    if (_chargement) return;
    _chargement = true;
    notifyListeners();

    if (_produits.isEmpty) {
      await _chargerDepuisCache();
      if (_ferme) return;
      notifyListeners();
    }

    try {
      _produits = await _api.chargerProduits();
      _depuisCache = false;
      _erreur = null;
      await _enregistrerCache();
    } on ApiException catch (e) {
      _erreur = e.message;
      await _chargerDepuisCache();
    } finally {
      _chargement = false;
      if (!_ferme) notifyListeners();
    }
  }

  Future<void> _chargerDepuisCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texte = prefs.getString(_cleCache);
      if (texte == null) return;
      _produits = (jsonDecode(texte) as List)
          .map((e) => Produit.fromJson(e as Map<String, dynamic>))
          .toList();
      _depuisCache = _produits.isNotEmpty;
    } catch (e) {
      debugPrint('Cache des produits illisible : $e');
    }
  }

  Future<void> _enregistrerCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cleCache,
        jsonEncode(_produits.map((p) => p.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Cache des produits impossible à écrire : $e');
    }
  }

  @override
  void dispose() {
    _ferme = true;
    _verification.cancel();
    super.dispose();
  }
}
