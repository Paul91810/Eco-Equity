import 'package:flutter/material.dart';

import '../../../../core/utils/app_formatters.dart';
import '../../domain/entities/portfolio_holding.dart';
import '../../domain/entities/stock_alternative.dart';

class HoldingCard extends StatelessWidget {
  const HoldingCard({
    super.key,
    required this.holding,
    required this.onRemove,
    this.alternatives = const [],
  });

  final PortfolioHolding holding;
  final VoidCallback onRemove;
  final List<StockAlternative> alternatives;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scoreColor = _scoreColor(
      holding.sustainability.esgScore,
      colorScheme,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final isCompact = cardWidth < 420;
        final metricsColumns = cardWidth >= 940
            ? 4
            : cardWidth >= 560
            ? 2
            : 1;
        final metricsSpacing = 12.0;
        final metricWidth = metricsColumns == 1
            ? cardWidth
            : (cardWidth - ((metricsColumns - 1) * metricsSpacing)) /
                  metricsColumns;
        final trend = holding.sustainability.emissionsTrendTons;
        final maxTrendValue = trend.reduce(
          (current, next) => current > next ? current : next,
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 18),
          padding: EdgeInsets.all(isCompact ? 16 : 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: colorScheme.surface.withAlpha(230),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isCompact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SymbolBadge(
                          symbol: holding.symbol,
                          scoreColor: scoreColor,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: onRemove,
                          tooltip: 'Remove holding',
                          icon: const Icon(Icons.delete_outline_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      holding.companyName,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${holding.exchange} - ${AppFormatters.shares(holding.shares)} shares',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SymbolBadge(
                      symbol: holding.symbol,
                      scoreColor: scoreColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            holding.companyName,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${holding.exchange} - ${AppFormatters.shares(holding.shares)} shares',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onRemove,
                      tooltip: 'Remove holding',
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              const SizedBox(height: 18),
              Wrap(
                spacing: metricsSpacing,
                runSpacing: metricsSpacing,
                children: [
                  SizedBox(
                    width: metricWidth,
                    child: _MetricPill(
                      label: 'Market value',
                      value: AppFormatters.currency(
                        holding.marketValue,
                        compact: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: metricWidth,
                    child: _MetricPill(
                      label: 'Live price',
                      value: AppFormatters.currency(holding.quote.price),
                      tone: holding.quote.changePercent >= 0
                          ? const Color(0xFF1E8F5A)
                          : colorScheme.error,
                      caption: AppFormatters.signedPercent(
                        holding.quote.changePercent,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: metricWidth,
                    child: _MetricPill(
                      label: 'ESG score',
                      value:
                          '${holding.sustainability.esgScore.toStringAsFixed(0)} / 100',
                      tone: scoreColor,
                      caption: holding.sustainability.sustainabilityRating,
                    ),
                  ),
                  SizedBox(
                    width: metricWidth,
                    child: _MetricPill(
                      label: 'CO2 impact',
                      value: AppFormatters.emissions(holding.co2ImpactTons),
                      caption: AppFormatters.companyEmissions(
                        holding.sustainability.annualCo2EmissionsTons,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Emissions trend', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: trend
                    .map((value) {
                      final barHeight = maxTrendValue == 0
                          ? 0.0
                          : (value / maxTrendValue) * 54;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                height: 16,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    AppFormatters.emissions(value),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: barHeight + 18,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      scoreColor,
                                      scoreColor.withAlpha(70),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
              if (alternatives.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('Eco alternatives', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                ...alternatives.map(
                  (alternative) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: colorScheme.surfaceContainerHighest.withAlpha(140),
                    ),
                    child: cardWidth < 540
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${alternative.symbol} - ${alternative.companyName}',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alternative.reason,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Chip(
                                    label: Text(
                                      alternative.sustainabilityRating,
                                    ),
                                  ),
                                  Text(
                                    '${alternative.estimatedCo2SavingsPercent.toStringAsFixed(0)}% lower CO2',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: const Color(0xFF1E8F5A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${alternative.symbol} - ${alternative.companyName}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      alternative.reason,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Chip(
                                    label: Text(
                                      alternative.sustainabilityRating,
                                    ),
                                  ),
                                  Text(
                                    '${alternative.estimatedCo2SavingsPercent.toStringAsFixed(0)}% lower CO2',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: const Color(0xFF1E8F5A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Color _scoreColor(double score, ColorScheme colorScheme) {
    if (score >= 80) {
      return const Color(0xFF1E8F5A);
    }
    if (score >= 65) {
      return colorScheme.primary;
    }
    if (score >= 50) {
      return const Color(0xFFD9902B);
    }
    return colorScheme.error;
  }
}

class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge({required this.symbol, required this.scoreColor});

  final String symbol;
  final Color scoreColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: scoreColor.withAlpha(22),
      ),
      child: Text(
        symbol,
        style: theme.textTheme.titleMedium?.copyWith(
          color: scoreColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.value,
    this.caption,
    this.tone,
  });

  final String label;
  final String value;
  final String? caption;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final resolvedTone = tone ?? colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: colorScheme.surfaceContainerHighest.withAlpha(120),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: resolvedTone,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(
              caption!,
              style: theme.textTheme.labelMedium?.copyWith(color: resolvedTone),
            ),
          ],
        ],
      ),
    );
  }
}
