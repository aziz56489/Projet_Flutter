import 'package:flutter/material.dart';

import '../screens/purchase_form_screen.dart';

class DialogueBudget extends StatefulWidget {
  final double? budget;

  const DialogueBudget({super.key, this.budget});

  @override
  State<DialogueBudget> createState() => _DialogueBudgetState();
}

class _DialogueBudgetState extends State<DialogueBudget> {
  final _cle = GlobalKey<FormState>();
  late final _montant = TextEditingController(
    text: widget.budget?.toStringAsFixed(3) ?? '',
  );

  @override
  void dispose() {
    _montant.dispose();
    super.dispose();
  }

  void _valider() {
    if (!_cle.currentState!.validate()) return;
    Navigator.pop(context, lireNombre(_montant.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mon budget'),
      content: Form(
        key: _cle,
        child: TextFormField(
          controller: _montant,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Montant (DT)'),
          validator: validerNombre,
          onFieldSubmitted: (_) => _valider(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _valider, child: const Text('Valider')),
      ],
    );
  }
}
