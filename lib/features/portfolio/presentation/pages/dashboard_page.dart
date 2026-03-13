import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../domain/entities/portfolio_holding.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/add_holding_sheet.dart';
import '../widgets/green_score_gauge.dart';
import '../widgets/holding_card.dart';
import '../widgets/scroll_reveal.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);
  final ValueNotifier<bool> _isScrollingDown = ValueNotifier<bool>(false);

  bool _showFloatingAction = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _scrollOffset.dispose();
    _isScrollingDown.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    _scrollOffset.value = position.pixels;

    final isDown = position.userScrollDirection == ScrollDirection.reverse;
    if (_isScrollingDown.value != isDown) {
      _isScrollingDown.value = isDown;
    }

    final shouldShowFloatingAction = !isDown || position.pixels < 72;
    if (shouldShowFloatingAction != _showFloatingAction && mounted) {
      setState(() {
        _showFloatingAction = shouldShowFloatingAction;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PortfolioProvider, ThemeController>(
      builder: (context, provider, themeController, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final isCompact = screenWidth < 380;
        final isTablet = screenWidth >= 700;
        final isWide = screenWidth >= 1100;
        final horizontalPadding = isWide
            ? 32.0
            : isTablet
            ? 24.0
            : (isCompact ? 16.0 : 20.0);
        final maxContentWidth = isWide ? 1120.0 : 960.0;

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: IgnorePointer(
            ignoring: !_showFloatingAction,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              offset: _showFloatingAction ? Offset.zero : const Offset(0, 1.4),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                opacity: _showFloatingAction ? 1 : 0,
                child: FloatingActionButton.extended(
                  onPressed: () => AddHoldingSheet.show(context),
                  icon: const Icon(Icons.add_chart_rounded),
                  label: const Text('Add stock'),
                ),
              ),
            ),
          ),
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colorScheme.surface, theme.scaffoldBackgroundColor],
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: provider.refreshPortfolio,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxContentWidth,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              16,
                              horizontalPadding,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (isCompact)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _TitleBlock(colorScheme: colorScheme),
                                      const SizedBox(height: 14),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: _ActionButtons(
                                          themeController: themeController,
                                          provider: provider,
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _TitleBlock(
                                          colorScheme: colorScheme,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      _ActionButtons(
                                        themeController: themeController,
                                        provider: provider,
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 22),
                                ScrollReveal(
                                  offsetListenable: _scrollOffset,
                                  isScrollingDownListenable: _isScrollingDown,
                                  child: _HeroPanel(
                                    onAddPressed: () =>
                                        AddHoldingSheet.show(context),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ScrollReveal(
                                  offsetListenable: _scrollOffset,
                                  isScrollingDownListenable: _isScrollingDown,
                                  distance: 18,
                                  child: Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      const _InfoChip(
                                        icon: Icons.bolt_rounded,
                                        label: 'Live Yahoo Finance quotes',
                                      ),
                                      _InfoChip(
                                        icon: Icons.eco_outlined,
                                        label: AppConfig.hasSustainabilityApi
                                            ? 'Configured ESG API'
                                            : 'Demo ESG fallback active',
                                      ),
                                    ],
                                  ),
                                ),
                                if (provider.errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  ScrollReveal(
                                    offsetListenable: _scrollOffset,
                                    isScrollingDownListenable: _isScrollingDown,
                                    distance: 16,
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        color: colorScheme.error.withAlpha(22),
                                        border: Border.all(
                                          color: colorScheme.error.withAlpha(
                                            80,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        provider.errorMessage!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: colorScheme.error,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (provider.isInitializing && provider.holdings.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (provider.summary.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyState(
                          onAddPressed: () => AddHoldingSheet.show(context),
                        ),
                      )
                    else
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxContentWidth,
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                22,
                                horizontalPadding,
                                110,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ScrollReveal(
                                    offsetListenable: _scrollOffset,
                                    isScrollingDownListenable: _isScrollingDown,
                                    child: GreenScoreGauge(
                                      score: provider.summary.greenScore,
                                      label: provider.summary.band,
                                      subtitle:
                                          'Weighted ESG performance blended with portfolio carbon intensity.',
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ScrollReveal(
                                    offsetListenable: _scrollOffset,
                                    isScrollingDownListenable: _isScrollingDown,
                                    distance: 18,
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        final columns = _metricGridColumns(
                                          constraints.maxWidth,
                                        );
                                        final spacing = 12.0;
                                        final cardWidth = columns == 1
                                            ? constraints.maxWidth
                                            : (constraints.maxWidth -
                                                      ((columns - 1) *
                                                          spacing)) /
                                                  columns;

                                        return Wrap(
                                          spacing: spacing,
                                          runSpacing: spacing,
                                          children: [
                                            SizedBox(
                                              width: cardWidth,
                                              child: _MetricCard(
                                                title: 'Portfolio value',
                                                value: AppFormatters.currency(
                                                  provider.summary.totalValue,
                                                  compact: true,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: cardWidth,
                                              child: _MetricCard(
                                                title: 'CO2 impact',
                                                value: AppFormatters.emissions(
                                                  provider
                                                      .summary
                                                      .totalCo2ImpactTons,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: cardWidth,
                                              child: _MetricCard(
                                                title: 'Average ESG',
                                                value:
                                                    '${provider.summary.averageEsgScore.toStringAsFixed(0)} / 100',
                                              ),
                                            ),
                                            SizedBox(
                                              width: cardWidth,
                                              child: _MetricCard(
                                                title: 'Gain / loss',
                                                value: AppFormatters.currency(
                                                  provider
                                                      .summary
                                                      .totalGainLoss,
                                                  compact: true,
                                                ),
                                                tone:
                                                    provider
                                                            .summary
                                                            .totalGainLoss >=
                                                        0
                                                    ? const Color(0xFF1E8F5A)
                                                    : colorScheme.error,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  if (provider.summary.cleanestHolding !=
                                          null ||
                                      provider.summary.highestImpactHolding !=
                                          null)
                                    ScrollReveal(
                                      offsetListenable: _scrollOffset,
                                      isScrollingDownListenable:
                                          _isScrollingDown,
                                      distance: 16,
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          final columns = _highlightGridColumns(
                                            constraints.maxWidth,
                                          );
                                          final spacing = 12.0;
                                          final cardWidth = columns == 1
                                              ? constraints.maxWidth
                                              : (constraints.maxWidth -
                                                        spacing) /
                                                    columns;

                                          return Wrap(
                                            spacing: spacing,
                                            runSpacing: spacing,
                                            children: [
                                              if (provider
                                                      .summary
                                                      .cleanestHolding !=
                                                  null)
                                                SizedBox(
                                                  width: cardWidth,
                                                  child: _HighlightCard(
                                                    title: 'Cleanest holding',
                                                    body:
                                                        '${provider.summary.cleanestHolding!.symbol} leads with an ESG score of ${provider.summary.cleanestHolding!.sustainability.esgScore.toStringAsFixed(0)}.',
                                                  ),
                                                ),
                                              if (provider
                                                      .summary
                                                      .highestImpactHolding !=
                                                  null)
                                                SizedBox(
                                                  width: cardWidth,
                                                  child: _HighlightCard(
                                                    title: 'Highest footprint',
                                                    body:
                                                        '${provider.summary.highestImpactHolding!.symbol} contributes ${AppFormatters.emissions(provider.summary.highestImpactHolding!.co2ImpactTons)} to portfolio impact.',
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  const SizedBox(height: 26),
                                  ScrollReveal(
                                    offsetListenable: _scrollOffset,
                                    isScrollingDownListenable: _isScrollingDown,
                                    distance: 14,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Holdings breakdown',
                                          style: theme.textTheme.headlineMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Each card combines live price movement with sustainability impact.',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ...provider.holdings.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final holding = entry.value;

                                    return ScrollReveal(
                                      key: ValueKey(
                                        'holding-${holding.symbol}',
                                      ),
                                      offsetListenable: _scrollOffset,
                                      isScrollingDownListenable:
                                          _isScrollingDown,
                                      distance: 18 + (index % 3) * 4,
                                      child: HoldingCard(
                                        holding: holding,
                                        alternatives:
                                            provider
                                                .alternativeSuggestions[holding
                                                .symbol] ??
                                            const [],
                                        onRemove: () =>
                                            _confirmRemove(context, holding),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    PortfolioHolding holding,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Remove ${holding.symbol}?'),
          content: Text(
            'This will remove ${holding.companyName} from your portfolio dashboard.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<PortfolioProvider>().removeHolding(holding.symbol);
    }
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Eco Equity', style: theme.textTheme.displayMedium),
        const SizedBox(height: 6),
        Text(
          'Track portfolio value and climate exposure side by side.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.themeController, required this.provider});

  final ThemeController themeController;
  final PortfolioProvider provider;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ThemeToggleButton(themeController: themeController),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Refresh portfolio',
          onPressed: provider.isRefreshing ? null : provider.refreshPortfolio,
          icon: provider.isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = themeController.isDarkMode;

    return Tooltip(
      message: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      child: Semantics(
        button: true,
        label: isDark ? 'Switch to light theme' : 'Switch to dark theme',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: themeController.toggleTheme,
            borderRadius: BorderRadius.circular(26),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeInOutCubicEmphasized,
              width: 84,
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [Color(0xFF0E1B2A), Color(0xFF214769)]
                      : const [Color(0xFFFFE6A3), Color(0xFFF6B35B)],
                ),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withAlpha(22)
                      : const Color(0xFFD98B35).withAlpha(70),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withAlpha(isDark ? 48 : 34),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 240),
                            opacity: isDark ? 0.45 : 1,
                            child: const Icon(
                              Icons.wb_sunny_rounded,
                              size: 16,
                              color: Color(0xFF6A3A00),
                            ),
                          ),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 240),
                            opacity: isDark ? 1 : 0.45,
                            child: const Icon(
                              Icons.nightlight_round,
                              size: 16,
                              color: Color(0xFFF1F6FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeInOutCubicEmphasized,
                    alignment: isDark
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeInOutCubicEmphasized,
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? const Color(0xFF10263C) : Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(isDark ? 46 : 26),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: AnimatedRotation(
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeInOutCubicEmphasized,
                        turns: isDark ? 1 : 0,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutBack,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.7,
                                  end: 1,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_rounded
                                : Icons.wb_sunny_rounded,
                            key: ValueKey(isDark),
                            size: 20,
                            color: isDark
                                ? const Color(0xFFE6F0FF)
                                : const Color(0xFFCF7A1A),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 380;
    final isWide = screenWidth >= 760;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 20 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3D2B), Color(0xFF1B6A45), Color(0xFFB8D3A7)],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withAlpha(42),
            blurRadius: 26,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.white.withAlpha(28),
                ),
                child: const Icon(Icons.eco_rounded, color: Colors.white),
              ),
              const Spacer(),
              Text(
                'Interview build',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white70,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          SizedBox(height: isWide ? 24 : 20),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'One portfolio. Two bottom lines.',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Monitor gains, carbon footprint, and ESG quality without leaving the same dashboard.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withAlpha(215),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                FilledButton.icon(
                  onPressed: onAddPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0A3D2B),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a holding'),
                ),
              ],
            )
          else ...[
            Text(
              'One portfolio. Two bottom lines.',
              style: theme.textTheme.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: isCompact ? 32 : null,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Monitor gains, carbon footprint, and ESG quality without leaving the same dashboard.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.white.withAlpha(215),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAddPressed,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A3D2B),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a holding'),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, this.tone});

  final String title;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isCompact = MediaQuery.sizeOf(context).width < 380;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 16 : 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colorScheme.surface.withAlpha(235),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: tone ?? colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: colorScheme.surfaceContainerHighest.withAlpha(120),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colorScheme.surfaceContainerHighest.withAlpha(100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 380 ? 16.0 : 24.0;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(horizontalPadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: EdgeInsets.all(screenWidth < 380 ? 20 : 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              color: colorScheme.surface.withAlpha(235),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.eco_outlined, size: 54, color: colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Your eco portfolio starts here',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Add a stock manually or search for one to populate the dashboard with price and sustainability data.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAddPressed,
                  icon: const Icon(Icons.add_chart_rounded),
                  label: const Text('Add your first stock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

int _metricGridColumns(double width) {
  if (width >= 1040) {
    return 4;
  }
  if (width >= 620) {
    return 2;
  }
  return 1;
}

int _highlightGridColumns(double width) {
  if (width >= 760) {
    return 2;
  }
  return 1;
}

