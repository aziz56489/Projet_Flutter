import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/panier_model.dart';
import '../providers/produits_model.dart';
import '../widgets/en_tete.dart';
import '../widgets/etat_chargement.dart';
import '../widgets/produit_card.dart';
import 'basket_screen.dart';
import 'dashboard_screen.dart';
import 'market_price_screen.dart';
import 'purchase_form_screen.dart';

/// Écran d'accueil : les produits en grille et le résumé du budget.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _onglet = 0;

  Widget _construireAccueil() {
    final etat = context.watch<ProduitsModel>();
    final panier = context.watch<PanierModel>();

    return Scaffold(
      appBar: enTete(
        context,
        titre: 'Marché & Budget',
        actions: [
          IconButton(
            tooltip: 'Liste des prix',
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MarketPriceScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Nouvel achat',
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => ouvrirFormulaire(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${panier.lignes.length} achat(s) · '
              '${panier.total.toStringAsFixed(3)} DT dépensés',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: etat.produits.isEmpty
                ? EtatChargement(etat: etat)
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisExtent: 230,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: etat.produits.length,
                    itemBuilder: (_, i) =>
                        ProduitCard(produit: etat.produits[i]),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nbAchats = context.watch<PanierModel>().lignes.length;

    return Scaffold(
      body: IndexedStack(
        index: _onglet,
        children: [
          _construireAccueil(),
          const DashboardScreen(),
          const BasketScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (i) => setState(() => _onglet = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Accueil',
          ),
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: nbAchats > 0,
              label: Text('$nbAchats'),
              child: const Icon(Icons.shopping_basket_outlined),
            ),
            label: 'Panier',
          ),
        ],
      ),
    );
  }
}
