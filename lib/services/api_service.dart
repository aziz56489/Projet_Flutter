import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/produit.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

class ApiService {
  static Uri _url(String chemin) => Uri.parse('${ApiConfig.baseUrl}$chemin');

  static const _cleCache = 'cache_produits';

  final http.Client _client;
  bool depuisCache = false;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static List<Produit> _decoder(String corps) => (jsonDecode(corps) as List)
      .map((e) => Produit.fromJson(e as Map<String, dynamic>))
      .toList();

  /// Produits de l'API, ou ceux du cache si l'API ne répond pas.
  Future<List<Produit>> chargerProduits() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final corps = await _telecharger();
      final produits = _decoder(corps);
      await prefs.setString(_cleCache, corps);
      depuisCache = false;
      return produits;
    } catch (e) {
      final cache = _lireCache(prefs);
      if (cache == null) throw _traduire(e);
      depuisCache = true;
      return cache;
    }
  }

  /// Envoie le produit à l'API, qui l'enregistre dans db.json.
  Future<void> ajouterProduit(Produit produit) async {
    final http.Response reponse;
    try {
      reponse = await _client
          .post(
            _url('/produits'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode(produit.toJson()..remove('id')),
          )
          .timeout(ApiConfig.timeout);
    } catch (e) {
      throw _traduire(e);
    }
    if (reponse.statusCode != 201) throw _refus(reponse);
  }

  static ApiException _refus(http.Response reponse) {
    try {
      final corps = jsonDecode(utf8.decode(reponse.bodyBytes));
      return ApiException((corps as Map)['erreur'] as String);
    } catch (e) {
      return ApiException('Erreur du serveur (${reponse.statusCode}).');
    }
  }

  Future<String> _telecharger() async {
    final reponse = await _client
        .get(_url('/produits'))
        .timeout(ApiConfig.timeout);
    if (reponse.statusCode != 200) {
      throw ApiException('Erreur du serveur (${reponse.statusCode}).');
    }
    return utf8.decode(reponse.bodyBytes);
  }

  List<Produit>? _lireCache(SharedPreferences prefs) {
    try {
      final cache = prefs.getString(_cleCache);
      return cache == null ? null : _decoder(cache);
    } catch (e) {
      return null; // cache illisible : on l'ignore
    }
  }

  static ApiException _traduire(Object e) => switch (e) {
    ApiException() => e,
    TimeoutException() => const ApiException(
      'Le serveur met trop de temps à répondre.',
    ),
    http.ClientException() => const ApiException(
      'Connexion impossible. Vérifiez votre réseau.',
    ),
    FormatException() || TypeError() => const ApiException(
      'Les données reçues sont invalides.',
    ),
    _ => const ApiException('Connexion sécurisée impossible.'),
  };
}
