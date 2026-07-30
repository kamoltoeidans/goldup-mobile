/// Riverpod provider for investment calculator logic.
///
/// Supports "ซื้อตอนนี้" (buy now) and "ซื้อย้อนหลัง" (buy in the past).
/// Result updates in real-time as gold price changes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../gold_price/providers/gold_price_provider.dart';

/// Buy mode: now (uses current price) or past (user enters buy price)
enum InvestmentBuyMode { now, past }

/// Preset for past buy - label + approximate DateTime
class PastBuyPreset {
  const PastBuyPreset(this.label, this.dateTime);
  final String label;
  final DateTime dateTime;
}

/// Result of investment calculation (all values in THB, unit = บาททอง)
class InvestmentCalculatorResult {
  const InvestmentCalculatorResult({
    required this.investmentAmount,
    required this.buyPricePerBahtGold,
    required this.quantityBahtGold,
    required this.currentValue,
    required this.profitLoss,
    this.buyMode = InvestmentBuyMode.now,
    this.pastBuyLabel,
  });

  /// Amount user invested (THB)
  final double investmentAmount;

  /// Price per บาททอง when user "invested"
  final double buyPricePerBahtGold;

  /// Gold quantity in บาททอง (1 บาททอง = 15.244g)
  final double quantityBahtGold;

  /// Current value in THB based on latest gold price
  final double currentValue;

  /// Profit or loss in THB (negative = loss)
  final double profitLoss;

  /// Whether this was "buy now" or "buy in past"
  final InvestmentBuyMode buyMode;

  /// Label for past buy (e.g. "สัปดาห์ที่แล้ว เที่ยง")
  final String? pastBuyLabel;
}

/// Buy mode: now or past
final investmentBuyModeProvider = StateProvider<InvestmentBuyMode>((ref) => InvestmentBuyMode.now);

/// Selected past buy preset (for display). Null = not selected or in "now" mode.
final investmentPastBuyPresetProvider = StateProvider<PastBuyPreset?>((ref) => null);

/// User's investment amount (THB). Null = not set.
final investmentAmountProvider = StateProvider<double?>((ref) => null);

/// Buy price per บาททอง - from current price (now) or user input (past).
final investmentBuyPriceProvider = StateProvider<double?>((ref) => null);

/// Computes result. Updates in real-time as gold price changes.
final investmentCalculatorProvider =
    Provider<InvestmentCalculatorResult?>((ref) {
  final amount = ref.watch(investmentAmountProvider);
  final buyPrice = ref.watch(investmentBuyPriceProvider);
  final goldPrice = ref.watch(goldPriceProvider).valueOrNull;
  final buyMode = ref.watch(investmentBuyModeProvider);
  final pastPreset = ref.watch(investmentPastBuyPresetProvider);

  if (amount == null || amount <= 0 || buyPrice == null || buyPrice <= 0) {
    return null;
  }
  final currentPrice = goldPrice?.priceThbPerBahtGold ?? buyPrice;
  final quantityBahtGold = amount / buyPrice;
  final currentValue = quantityBahtGold * currentPrice;
  final profitLoss = currentValue - amount;

  return InvestmentCalculatorResult(
    investmentAmount: amount,
    buyPricePerBahtGold: buyPrice,
    quantityBahtGold: quantityBahtGold,
    currentValue: currentValue,
    profitLoss: profitLoss,
    buyMode: buyMode,
    pastBuyLabel: pastPreset?.label,
  );
});
