import 'package:flutter/material.dart';

import 'basket_screen.dart';
import 'market_price_screen.dart';
import 'purchase_form_screen.dart';

/// Écran d'accueil : point de départ vers les autres écrans.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Marché & Budget')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(
            Icons.storefront,
            size: 90,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Suivez les prix des marchés de Bizerte et gérez votre budget courses.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          _MenuCard(
            icon: Icons.list_alt,
            titre: 'Prix du marché',
            sousTitre: 'Consulter les prix moyens des produits',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MarketPriceScreen()),
            ),
          ),
          _MenuCard(
            icon: Icons.shopping_basket,
            titre: 'Mon panier',
            sousTitre: 'Voir les achats et le total dépensé',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BasketScreen()),
            ),
          ),
          _MenuCard(
            icon: Icons.add_shopping_cart,
            titre: 'Nouvel achat',
            sousTitre: 'Enregistrer un achat',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PurchaseFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte cliquable réutilisée pour chaque entrée du menu.
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String titre;
  final String sousTitre;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.titre,
    required this.sousTitre,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(titre),
        subtitle: Text(sousTitre),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
