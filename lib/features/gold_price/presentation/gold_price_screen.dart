/// Gold price display screen.
///
/// Shows live gold price in USD, THB, and Thai Baht Gold units.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auto_refresh_tick_provider.dart';
import '../../currency/providers/currency_provider.dart';
import '../domain/gold_price_entity.dart';
import '../providers/gold_price_provider.dart';
import '../providers/gold_price_service_provider.dart';

/// Main screen displaying gold prices
class GoldPriceScreen extends ConsumerWidget {
  const GoldPriceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(autoRefreshTickProvider); // Keep 30s auto-refresh stream active while on screen
    final display = ref.watch(goldPriceDisplayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gold Up'),
        actions: [
          IconButton(
            icon: display.isRefreshing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: display.isRefreshing
                ? null
                : () {
                    ref.invalidate(goldPriceCacheProvider);
                    ref.invalidate(liveGoldPriceUsdProvider);
                    ref.invalidate(usdToThbProvider);
                  },
          ),
        ],
      ),
      body: _buildBody(context, ref, display),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    GoldPriceDisplay display,
  ) {
    if (display.isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (display.value != null) {
      if (display.error == null) {
        return _GoldPriceContent(goldPrice: display.value!);
      }
      return Column(
        children: [
          Expanded(
            child: _GoldPriceContent(goldPrice: display.value!),
          ),
          Material(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Error: ${display.error}')),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(goldPriceCacheProvider);
                      ref.invalidate(liveGoldPriceUsdProvider);
                      ref.invalidate(usdToThbProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: ${display.error}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(goldPriceCacheProvider);
              ref.invalidate(liveGoldPriceUsdProvider);
              ref.invalidate(usdToThbProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// Content widget displaying gold price cards
class _GoldPriceContent extends StatelessWidget {
  const _GoldPriceContent({required this.goldPrice});

  final GoldPriceEntity goldPrice;

  @override
  Widget build(BuildContext context) {
    final goldSource =
        goldPrice.isFromLiveApi ? 'ดึงจริง' : 'Mock (offline)';
    final rateSource = goldPrice.isUsdToThbFromLiveApi ? 'ดึงจริง' : 'Default';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Source badges
          Column(
            children: [
              _SourceBadge(
                label: 'ราคาทอง',
                value: goldSource,
                isLive: goldPrice.isFromLiveApi,
              ),
              const SizedBox(height: 8),
              _SourceBadge(
                label: 'อัตรา USD/THB',
                value: rateSource,
                isLive: goldPrice.isUsdToThbFromLiveApi,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PriceCard(
            title: 'XAU/USD (per troy oz)',
            value: '\$${goldPrice.priceUsdPerOz.toStringAsFixed(2)}',
            subtitle: 'Live spot price',
          ),
          const SizedBox(height: 12),
          _PriceCard(
            title: 'THB (per troy oz)',
            value: '฿${goldPrice.priceThbPerOz.toStringAsFixed(2)}',
            subtitle:
                'USD/THB: ${goldPrice.usdToThbRate.toStringAsFixed(2)} (${goldPrice.isUsdToThbFromLiveApi ? 'ดึงจริง' : 'Default'})',
          ),
          const SizedBox(height: 12),
          _PriceCard(
            title: '1 Baht Gold (15.244g)',
            value: '฿${goldPrice.priceThbPerBahtGold.toStringAsFixed(2)}',
            subtitle: 'Thai standard unit',
          ),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({
    required this.label,
    required this.value,
    required this.isLive,
  });

  final String label;
  final String value;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isLive
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.orange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isLive ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isLive ? Icons.wifi : Icons.wifi_off,
            size: 20,
            color: isLive ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: $value',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color:
                  isLive ? Colors.green.shade800 : Colors.orange.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
