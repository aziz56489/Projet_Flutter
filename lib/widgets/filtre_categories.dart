import 'dart:ui';

import 'package:flutter/material.dart';

import '../providers/produits_model.dart';

/// Filtre horizontal : « Toutes », puis une puce par catégorie.
class FiltreCategories extends StatelessWidget {
  final ProduitsModel etat;

  const FiltreCategories({super.key, required this.etat});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      // Sur le web et Windows, permet aussi de faire glisser à la souris.
      behavior: ScrollConfiguration.of(context)
          .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            for (final String? c in [null, ...etat.categories])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c ?? 'Toutes'),
                  selected: etat.categorie == c,
                  onSelected: (_) => etat.filtrer(c),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
