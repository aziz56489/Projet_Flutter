import 'package:flutter/material.dart';

import '../providers/produits_model.dart';

class EtatChargement extends StatelessWidget {
  final ProduitsModel etat;

  const EtatChargement({super.key, required this.etat});

  @override
  Widget build(BuildContext context) {
    if (etat.chargement) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              etat.erreur == null ? Icons.inbox : Icons.cloud_off,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              etat.erreur ?? 'Aucun produit disponible.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              onPressed: etat.charger,
            ),
          ],
        ),
      ),
    );
  }
}
