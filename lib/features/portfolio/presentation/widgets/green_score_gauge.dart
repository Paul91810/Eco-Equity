import 'package:flutter/material.dart';

class GreenScoreGauge extends StatelessWidget {
  const GreenScoreGauge({
    super.key,
    required this.score,
    required this.label,
    required this.subtitle,
  });

  final double score;
  final String label;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final gaugeColor = _gaugeColor(score, colorScheme);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 380;
    final isWide = screenWidth >= 760;
    final gaugeSize = (screenWidth * (isWide ? 0.2 : 0.42)).clamp(136.0, 180.0);
    final progressSize = gaugeSize - (isCompact ? 14.0 : 16.0);
    final strokeWidth = isCompact ? 12.0 : 16.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 18 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.surface, colorScheme.surfaceContainerHighest],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withAlpha(30),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Green Score',
                            style: theme.textTheme.titleLarge,
                          ),
                          Chip(
                            label: Text(label),
                            backgroundColor: gaugeColor.withAlpha(28),
                            labelStyle: TextStyle(
                              color: gaugeColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 28),
                _GaugeDial(
                  score: score,
                  gaugeColor: gaugeColor,
                  colorScheme: colorScheme,
                  gaugeSize: gaugeSize,
                  progressSize: progressSize,
                  strokeWidth: strokeWidth,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Green Score', style: theme.textTheme.titleLarge),
                    Chip(
                      label: Text(label),
                      backgroundColor: gaugeColor.withAlpha(28),
                      labelStyle: TextStyle(
                        color: gaugeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: _GaugeDial(
                    score: score,
                    gaugeColor: gaugeColor,
                    colorScheme: colorScheme,
                    gaugeSize: gaugeSize,
                    progressSize: progressSize,
                    strokeWidth: strokeWidth,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
    );
  }

  Color _gaugeColor(double value, ColorScheme colorScheme) {
    if (value >= 80) {
      return const Color(0xFF22A36A);
    }
    if (value >= 65) {
      return colorScheme.primary;
    }
    if (value >= 50) {
      return const Color(0xFFD9902B);
    }
    return colorScheme.error;
  }
}

class _GaugeDial extends StatelessWidget {
  const _GaugeDial({
    required this.score,
    required this.gaugeColor,
    required this.colorScheme,
    required this.gaugeSize,
    required this.progressSize,
    required this.strokeWidth,
  });

  final double score;
  final Color gaugeColor;
  final ColorScheme colorScheme;
  final double gaugeSize;
  final double progressSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: gaugeSize,
          height: gaugeSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: gaugeSize,
                height: gaugeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [gaugeColor.withAlpha(60), gaugeColor.withAlpha(5)],
                  ),
                ),
              ),
              SizedBox(
                width: progressSize,
                height: progressSize,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: gaugeColor,
                  backgroundColor: colorScheme.outlineVariant.withAlpha(90),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    score.toStringAsFixed(0),
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: gaugeColor,
                      fontSize: gaugeSize < 150 ? 38 : null,
                    ),
                  ),
                  Text(
                    '/100',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
