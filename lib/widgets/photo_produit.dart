import 'package:flutter/material.dart';

import '../models/produit.dart';

class PhotoProduit extends StatelessWidget {
  final Produit produit;
  final double? largeur;
  final double? hauteur;

  const PhotoProduit({
    super.key,
    required this.produit,
    this.largeur,
    this.hauteur,
  });

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        produit.photo,
        width: largeur,
        height: hauteur,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: largeur,
          height: hauteur,
          color: couleurs.surfaceContainerHighest,
          child: Icon(Icons.image_not_supported, color: couleurs.outline),
        ),
      ),
    );
  }
}
