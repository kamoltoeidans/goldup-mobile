/// Main application widget for Gold Tracker.
///
/// Configures MaterialApp with theme, routes, and home screen.
library;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/gold_price/presentation/gold_price_screen.dart';
import '../features/investment_calculator/presentation/investment_calculator_screen.dart';

/// Root application widget
class GoldTrackerApp extends StatelessWidget {
  const GoldTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gold Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const _HomeScaffold(),
    );
  }
}

/// Home scaffold with bottom navigation for Gold Price and Calculator
class _HomeScaffold extends StatefulWidget {
  const _HomeScaffold();

  @override
  State<_HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<_HomeScaffold> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    GoldPriceScreen(),
    InvestmentCalculatorScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Gold Price',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
        ],
      ),
    );
  }
}
