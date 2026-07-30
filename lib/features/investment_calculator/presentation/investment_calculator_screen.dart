/// Investment calculator screen.
///
/// Supports "ซื้อตอนนี้" and "ซื้อย้อนหลัง" (preset: สัปดาห์ที่แล้ว, เมื่อวาน, etc.)
/// Result updates in real-time as gold price changes.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/investment_calculator_provider.dart';
import '../../gold_price/providers/gold_price_provider.dart';
import '../../../core/providers/auto_refresh_tick_provider.dart';

/// Presets for "ซื้อย้อนหลัง"
List<PastBuyPreset> get _pastBuyPresets {
  final now = DateTime.now();
  final todayNoon = DateTime(now.year, now.month, now.day, 12, 0);
  return [
    PastBuyPreset(
      'สัปดาห์ที่แล้ว เที่ยง',
      todayNoon.subtract(const Duration(days: 7)),
    ),
    PastBuyPreset(
      'เมื่อวาน เที่ยง',
      todayNoon.subtract(const Duration(days: 1)),
    ),
    PastBuyPreset(
      '3 วันที่แล้ว เที่ยง',
      todayNoon.subtract(const Duration(days: 3)),
    ),
  ];
}

/// Investment calculator screen
class InvestmentCalculatorScreen extends ConsumerStatefulWidget {
  const InvestmentCalculatorScreen({super.key});

  @override
  ConsumerState<InvestmentCalculatorScreen> createState() =>
      _InvestmentCalculatorScreenState();
}

class _InvestmentCalculatorScreenState
    extends ConsumerState<InvestmentCalculatorScreen> {
  final _investmentController = TextEditingController();
  final _buyPriceController = TextEditingController();

  @override
  void dispose() {
    _investmentController.dispose();
    _buyPriceController.dispose();
    super.dispose();
  }

  void _onModeChanged(InvestmentBuyMode mode) {
    ref.read(investmentBuyModeProvider.notifier).state = mode;
    ref.read(investmentPastBuyPresetProvider.notifier).state = null;
    ref.read(investmentBuyPriceProvider.notifier).state = null;
    _buyPriceController.clear();
  }

  void _onAmountChanged(String value, double? currentPrice) {
    final amount = double.tryParse(value);
    final mode = ref.read(investmentBuyModeProvider);
    if (amount != null && amount > 0) {
      ref.read(investmentAmountProvider.notifier).state = amount;
      if (mode == InvestmentBuyMode.now && currentPrice != null && currentPrice > 0) {
        ref.read(investmentBuyPriceProvider.notifier).state = currentPrice;
      }
    } else {
      ref.read(investmentAmountProvider.notifier).state = null;
      if (mode == InvestmentBuyMode.now) {
        ref.read(investmentBuyPriceProvider.notifier).state = null;
      }
    }
  }

  void _onBuyPriceChanged(String value) {
    final price = double.tryParse(value);
    if (price != null && price > 0) {
      ref.read(investmentBuyPriceProvider.notifier).state = price;
    } else {
      ref.read(investmentBuyPriceProvider.notifier).state = null;
    }
  }

  void _onPresetTapped(PastBuyPreset preset) {
    ref.read(investmentPastBuyPresetProvider.notifier).state = preset;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(autoRefreshTickProvider);
    final goldPriceAsync = ref.watch(goldPriceProvider);
    final calculatorState = ref.watch(investmentCalculatorProvider);
    final buyMode = ref.watch(investmentBuyModeProvider);
    final pastPreset = ref.watch(investmentPastBuyPresetProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment Calculator'),
      ),
      body: goldPriceAsync.when(
        data: (goldPrice) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Current price
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ราคาทองปัจจุบัน (ต่อบาททอง)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '฿${goldPrice.priceThbPerBahtGold.toStringAsFixed(0)} บาท',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Mode toggle
              SegmentedButton<InvestmentBuyMode>(
                segments: const [
                  ButtonSegment(value: InvestmentBuyMode.now, label: Text('ซื้อตอนนี้')),
                  ButtonSegment(value: InvestmentBuyMode.past, label: Text('ซื้อย้อนหลัง')),
                ],
                selected: {buyMode},
                onSelectionChanged: (s) => _onModeChanged(s.first),
              ),
              const SizedBox(height: 24),

              // Past buy presets
              if (buyMode == InvestmentBuyMode.past) ...[
                Text(
                  'ซื้อเมื่อไหร่?',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _pastBuyPresets.map((p) {
                    final isSelected = pastPreset?.label == p.label;
                    return FilterChip(
                      label: Text(p.label),
                      selected: isSelected,
                      onSelected: (_) => _onPresetTapped(p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _buyPriceController,
                  decoration: const InputDecoration(
                    labelText: 'ราคาทองตอนนั้น (บาท/บาททอง)',
                    hintText: 'เช่น 44500',
                    border: OutlineInputBorder(),
                    helperText: 'ใส่ราคาตามประวัติร้านทองหรือหน้าจอ Gold Up',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: _onBuyPriceChanged,
                ),
                const SizedBox(height: 16),
              ],

              // Amount input
              TextField(
                controller: _investmentController,
                decoration: InputDecoration(
                  labelText: 'จำนวนเงินที่${buyMode == InvestmentBuyMode.past ? 'ลงทุน' : 'จะลงทุน'} (บาท)',
                  hintText: 'เช่น 100000',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (v) => _onAmountChanged(v, goldPrice.priceThbPerBahtGold),
              ),
              const SizedBox(height: 8),
              Text(
                buyMode == InvestmentBuyMode.now
                    ? 'ใส่จำนวนเงิน ระบบซื้อที่ราคาปัจจุบัน กำไร/ขาดทุนอัปเดต real-time'
                    : 'ใส่จำนวนเงินและราคาตอนซื้อ เพื่อดูว่าตอนนี้กำไร/ขาดทุนเท่าไร',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),

              // Result
              if (calculatorState != null) ...[
                Card(
                  color: calculatorState.profitLoss >= 0
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ผลลัพธ์',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (calculatorState.pastBuyLabel != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'ซื้อเมื่อ ${calculatorState.pastBuyLabel}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          'ซื้อที่ ฿${calculatorState.buyPricePerBahtGold.toStringAsFixed(0)}/บาททอง',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        _ResultRow(
                          label: 'ปริมาณทอง (บาททอง)',
                          value: calculatorState.quantityBahtGold.toStringAsFixed(2),
                        ),
                        _ResultRow(
                          label: 'มูลค่าปัจจุบัน',
                          value:
                              '฿${calculatorState.currentValue.toStringAsFixed(0)} บาท',
                        ),
                        _ResultRow(
                          label: 'กำไร/ขาดทุน',
                          value:
                              '฿${calculatorState.profitLoss.toStringAsFixed(0)} บาท',
                          valueColor: calculatorState.profitLoss >= 0
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
