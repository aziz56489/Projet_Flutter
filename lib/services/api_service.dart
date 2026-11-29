import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/produit.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);
}

class ApiService {
  static Uri _url(String chemin) => Uri.parse('${ApiConfig.baseUrl}$chemin');

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Produit>> chargerProduits() async {
    try {
      final reponse = await _client
          .get(_url('/produits'))
          .timeout(ApiConfig.timeout);
      if (reponse.statusCode != 200) {
        throw ApiException('Erreur du serveur (${reponse.statusCode}).');
      }
      final liste = jsonDecode(utf8.decode(reponse.bodyBytes)) as List;
      return liste
          .map((e) => Produit.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const ApiException('Le serveur met trop de temps à répondre.');
    } on http.ClientException {
      throw const ApiException('Connexion impossible. Vérifiez votre réseau.');
    } on FormatException {
      throw const ApiException('Les données reçues sont invalides.');
    } on ApiException {
      rethrow;
    } on Exception {
      throw const ApiException('Connexion sécurisée impossible.');
    } on TypeError {
      throw const ApiException('Les données reçues sont invalides.');
    }
  }
}
