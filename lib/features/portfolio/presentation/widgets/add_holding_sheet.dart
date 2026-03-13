import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/stock_search_result.dart';
import '../providers/portfolio_provider.dart';

class AddHoldingSheet extends StatefulWidget {
  const AddHoldingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddHoldingSheet(),
    );
  }

  @override
  State<AddHoldingSheet> createState() => _AddHoldingSheetState();
}

class _AddHoldingSheetState extends State<AddHoldingSheet> {
  final _manualFormKey = GlobalKey<FormState>();
  final _manualSymbolController = TextEditingController();
  final _manualNameController = TextEditingController();
  final _manualSharesController = TextEditingController(text: '1');
  final _manualCostController = TextEditingController();
  final _searchController = TextEditingController();
  bool _isSubmittingManual = false;

  @override
  void dispose() {
    _manualSymbolController.dispose();
    _manualNameController.dispose();
    _manualSharesController.dispose();
    _manualCostController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isCompact = size.width < 380;
    final isTablet = size.width >= 700;
    final sheetWidth = isTablet ? 640.0 : double.infinity;
    final tabHeight = (size.height * (size.width > size.height ? 0.8 : 0.68))
        .clamp(400.0, 620.0);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: sheetWidth),
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(34),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 20,
                14,
                isCompact ? 16 : 20,
                20,
              ),
              child: DefaultTabController(
                length: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Add to portfolio',
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withAlpha(110),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const TabBar(
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(text: 'Search'),
                          Tab(text: 'Manual'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: tabHeight,
                      child: TabBarView(
                        children: [
                          _SearchTab(
                            controller: _searchController,
                            onSelect: (result) async {
                              final added = await _showPositionDetails(result);
                              if (!context.mounted || !added) return;
                              Navigator.of(context).pop();
                            },
                          ),
                          SingleChildScrollView(
                            child: Form(
                              key: _manualFormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Manual entry',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Use this when you already know the ticker and purchase details.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  TextFormField(
                                    controller: _manualSymbolController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'Ticker symbol',
                                      hintText: 'AAPL',
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Enter a stock symbol';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _manualNameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Company name',
                                      hintText: 'Apple Inc. (optional)',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (isCompact)
                                    Column(
                                      children: [
                                        TextFormField(
                                          controller: _manualSharesController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[0-9.]'),
                                            ),
                                          ],
                                          decoration: const InputDecoration(
                                            labelText: 'Shares',
                                          ),
                                          validator: (value) {
                                            final parsed = _parseDouble(value);
                                            if (parsed == null || parsed <= 0) {
                                              return 'Invalid';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        TextFormField(
                                          controller: _manualCostController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[0-9.]'),
                                            ),
                                          ],
                                          decoration: const InputDecoration(
                                            labelText: 'Average cost',
                                            prefixText: r'$',
                                          ),
                                          validator: (value) {
                                            final parsed = _parseDouble(value);
                                            if (parsed == null || parsed <= 0) {
                                              return 'Invalid';
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    )
                                  else
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: _manualSharesController,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[0-9.]'),
                                              ),
                                            ],
                                            decoration: const InputDecoration(
                                              labelText: 'Shares',
                                            ),
                                            validator: (value) {
                                              final parsed = _parseDouble(
                                                value,
                                              );
                                              if (parsed == null ||
                                                  parsed <= 0) {
                                                return 'Invalid';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextFormField(
                                            controller: _manualCostController,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[0-9.]'),
                                              ),
                                            ],
                                            decoration: const InputDecoration(
                                              labelText: 'Average cost',
                                              prefixText: r'$',
                                            ),
                                            validator: (value) {
                                              final parsed = _parseDouble(
                                                value,
                                              );
                                              if (parsed == null ||
                                                  parsed <= 0) {
                                                return 'Invalid';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: _isSubmittingManual
                                          ? null
                                          : _submitManualEntry,
                                      icon: _isSubmittingManual
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.add_chart_rounded),
                                      label: const Text('Add holding'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitManualEntry() async {
    if (!_manualFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmittingManual = true;
    });

    final provider = context.read<PortfolioProvider>();
    await provider.addHolding(
      symbol: _manualSymbolController.text,
      companyName: _manualNameController.text.trim(),
      exchange: 'Manual entry',
      shares: _parseDouble(_manualSharesController.text) ?? 0,
      averageCost: _parseDouble(_manualCostController.text) ?? 0,
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _showPositionDetails(StockSearchResult result) async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PositionDetailsSheet(result: result),
    );
    return added ?? false;
  }

  double? _parseDouble(String? input) {
    if (input == null) {
      return null;
    }
    return double.tryParse(input.trim());
  }
}

class _SearchTab extends StatelessWidget {
  const _SearchTab({required this.controller, required this.onSelect});

  final TextEditingController controller;
  final ValueChanged<StockSearchResult> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 380;

    return Consumer<PortfolioProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              onChanged: provider.onSearchQueryChanged,
              decoration: const InputDecoration(
                labelText: 'Search stocks',
                hintText: 'Try AAPL, TSLA, NVDA...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 16),
            if (provider.isSearching) const LinearProgressIndicator(),
            if (!provider.isSearching && provider.searchQuery.trim().length < 2)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isCompact ? 14 : 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: theme.colorScheme.surfaceContainerHighest.withAlpha(
                    110,
                  ),
                ),
                child: Text(
                  'Search by company or ticker to pull live market data and add a position in one tap.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  provider.searchResults.isEmpty &&
                      provider.searchQuery.trim().length >= 2 &&
                      !provider.isSearching
                  ? Center(
                      child: Text(
                        'No matching stocks found.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    )
                  : ListView.builder(
                      itemCount: provider.searchResults.length,
                      itemBuilder: (context, index) {
                        final result = provider.searchResults[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 2,
                          ),
                          title: Text(result.name),
                          subtitle: Text(
                            '${result.symbol} - ${result.exchange}',
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                          ),
                          onTap: () => onSelect(result),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PositionDetailsSheet extends StatefulWidget {
  const _PositionDetailsSheet({required this.result});

  final StockSearchResult result;

  @override
  State<_PositionDetailsSheet> createState() => _PositionDetailsSheetState();
}

class _PositionDetailsSheetState extends State<_PositionDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _sharesController = TextEditingController(text: '1');
  final _averageCostController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _sharesController.dispose();
    _averageCostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final isCompact = size.width < 380;
    final maxWidth = size.width >= 700 ? 520.0 : double.infinity;

    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 20,
                18,
                isCompact ? 16 : 20,
                20,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.result.symbol,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.result.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (isCompact)
                      Column(
                        children: [
                          TextFormField(
                            controller: _sharesController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Shares',
                            ),
                            validator: (value) {
                              final parsed = double.tryParse(value ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _averageCostController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Average cost',
                              prefixText: r'$',
                            ),
                            validator: (value) {
                              final parsed = double.tryParse(value ?? '');
                              if (parsed == null || parsed <= 0) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _sharesController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Shares',
                              ),
                              validator: (value) {
                                final parsed = double.tryParse(value ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _averageCostController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Average cost',
                                prefixText: r'$',
                              ),
                              validator: (value) {
                                final parsed = double.tryParse(value ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Add position'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await context.read<PortfolioProvider>().addHolding(
      symbol: widget.result.symbol,
      companyName: widget.result.name,
      exchange: widget.result.exchange,
      shares: double.parse(_sharesController.text),
      averageCost: double.parse(_averageCostController.text),
    );

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }
}
