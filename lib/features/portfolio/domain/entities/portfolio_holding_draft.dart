class PortfolioHoldingDraft {
  const PortfolioHoldingDraft({
    required this.symbol,
    required this.companyName,
    required this.exchange,
    required this.shares,
    required this.averageCost,
  });

  final String symbol;
  final String companyName;
  final String exchange;
  final double shares;
  final double averageCost;

  PortfolioHoldingDraft copyWith({
    String? symbol,
    String? companyName,
    String? exchange,
    double? shares,
    double? averageCost,
  }) {
    return PortfolioHoldingDraft(
      symbol: symbol ?? this.symbol,
      companyName: companyName ?? this.companyName,
      exchange: exchange ?? this.exchange,
      shares: shares ?? this.shares,
      averageCost: averageCost ?? this.averageCost,
    );
  }
}
