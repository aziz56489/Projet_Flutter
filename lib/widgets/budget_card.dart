import 'package:flutter/material.dart';

import '../providers/panier_model.dart';
import 'dialogue_budget.dart';
import 'montant.dart';

class BudgetCard extends StatelessWidget {
  final PanierModel panier;

  const BudgetCard({super.key, required this.panier});

  Future<void> _modifier(BuildContext context) async {
    final montant = await showDialog<double>(
      context: context,
      builder: (_) => DialogueBudget(budget: panier.budget),
    );
    if (montant != null) panier.definirBudget(montant);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budget = panier.budget;
    final reste = panier.reste;

    if (budget == null || reste == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Aucun budget défini', style: theme.textTheme.titleMedium),
              Text('Déjà dépensé : ${formaterMontant(panier.total)}'),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.savings),
                label: const Text('Définir mon budget'),
                onPressed: () => _modifier(context),
              ),
            ],
          ),
        ),
      );
    }

    final depasse = reste < 0;
    final couleur = depasse
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  depasse ? Icons.warning : Icons.account_balance_wallet,
                  color: couleur,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(depasse ? 'Budget dépassé de' : 'Budget restant'),
                ),
                IconButton(
                  tooltip: 'Modifier le budget',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _modifier(context),
                ),
              ],
            ),
            Text(
              formaterMontant(reste.abs()),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (panier.total / budget).clamp(0.0, 1.0),
              minHeight: 8,
              color: couleur,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              '${formaterMontant(panier.total)} dépensés sur ${formaterMontant(budget)}',
            ),
          ],
        ),
      ),
    );
  }
}
