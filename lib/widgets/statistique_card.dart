import 'package:flutter/material.dart';

class StatistiqueCard extends StatelessWidget {
  final String titre;
  final String valeur;

  const StatistiqueCard(this.titre, this.valeur, {super.key});

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;

    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(titre, style: textes.bodySmall),
              Text(valeur, style: textes.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}
