import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/produits_model.dart';

AppBar enTete(
  BuildContext context, {
  required String titre,
  List<Widget>? actions,
}) {
  final etat = context.watch<ProduitsModel>();

  return AppBar(
    title: Text(titre),
    actions: actions,
    bottom: etat.erreur == null && !etat.depuisCache
        ? null
        : PreferredSize(
            preferredSize: const Size.fromHeight(32),
            child: _IndicateurHorsLigne(etat: etat),
          ),
  );
}

class _IndicateurHorsLigne extends StatelessWidget {
  final ProduitsModel etat;

  const _IndicateurHorsLigne({required this.etat});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Material(
      color: couleurs.errorContainer,
      child: InkWell(
        onTap: etat.chargement ? null : etat.charger,
        child: SizedBox(
          height: 32,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 18, color: couleurs.onErrorContainer),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  etat.depuisCache
                      ? 'Hors connexion · données en cache'
                      : 'Hors connexion',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: couleurs.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
