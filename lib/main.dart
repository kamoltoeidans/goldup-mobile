/// Gold Tracker - Main entry point
///
/// A production-ready Flutter app for tracking live gold prices (XAU/USD),
/// converting to THB and Thai Baht Gold units, and calculating investment P&L.
///
/// Architecture:
/// - core/     : Constants, theme, network (Dio), errors
/// - data/     : Data sources, models, repositories
/// - features/ : Feature modules (gold_price, investment_calculator)
/// - presentation/ : App-level UI (MaterialApp, routes)
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/app.dart';

void main() {
  // Ensures Flutter bindings are initialized before runApp
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // ProviderScope enables Riverpod state management across the app
    const ProviderScope(
      child: GoldTrackerApp(),
    ),
  );
}
