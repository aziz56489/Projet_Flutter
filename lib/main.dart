import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const MarcheEtBudgetApp());
}

class MarcheEtBudgetApp extends StatelessWidget {
  const MarcheEtBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marché & Budget',
      debugShowCheckedModeBanner: false,
      // Un seul thème pour toute l'application : mêmes couleurs partout.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green.shade700),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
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
