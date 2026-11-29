import 'package:flutter/material.dart';

import '../providers/panier_model.dart';
import 'montant.dart';

class DepensesCategories extends StatelessWidget {
  final PanierModel panier;

  const DepensesCategories({super.key, required this.panier});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final lignes = panier.depensesParCategorie.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        for (final ligne in lignes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(ligne.key)),
                    Text(
                      '${formaterMontant(ligne.value)} · '
                      '${(ligne.value / panier.total * 100).round()} %',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FractionallySizedBox(
                  widthFactor: ligne.value / lignes.first.value,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: couleurs.primary,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
