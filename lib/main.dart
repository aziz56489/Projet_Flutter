import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/panier_model.dart';
import 'providers/produits_model.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => ProduitsModel(ApiService())..charger(),
        ),
        ChangeNotifierProvider(create: (_) => PanierModel()..charger()),
      ],
      child: const MarcheEtBudgetApp(),
    ),
  );
}

class MarcheEtBudgetApp extends StatelessWidget {
  const MarcheEtBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final couleurs = ColorScheme.fromSeed(seedColor: Colors.green.shade700);

    return MaterialApp(
      title: 'Marché & Budget',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: couleurs,
        appBarTheme: AppBarTheme(
          backgroundColor: couleurs.primary,
          foregroundColor: couleurs.onPrimary,
          centerTitle: true,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
