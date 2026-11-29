import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/panier_model.dart';
import '../widgets/achat_tile.dart';
import '../widgets/budget_card.dart';
import '../widgets/depenses_categories.dart';
import '../widgets/en_tete.dart';
import '../widgets/montant.dart';
import '../widgets/section_title.dart';
import '../widgets/statistique_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final panier = context.watch<PanierModel>();
    final achats = panier.lignes.reversed.toList();

    return Scaffold(
      appBar: enTete(context, titre: 'Dashboard'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BudgetCard(panier: panier),
          const SizedBox(height: 8),
          if (achats.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Vos statistiques apparaîtront après votre premier achat.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Row(
              children: [
                StatistiqueCard('Achats', '${achats.length}'),
                StatistiqueCard(
                  'Moyenne par achat',
                  formaterMontant(panier.total / achats.length),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SectionTitle(title: 'Dépenses par catégorie'),
            const SizedBox(height: 8),
            DepensesCategories(panier: panier),
            const SizedBox(height: 16),
            SectionTitle(title: 'Mes achats'),
            for (final achat in achats) AchatTile(achat: achat),
          ],
        ],
      ),
    );
  }
}
