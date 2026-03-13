class StockAlternative {
  const StockAlternative({
    required this.symbol,
    required this.companyName,
    required this.sustainabilityRating,
    required this.esgScore,
    required this.estimatedCo2SavingsPercent,
    required this.reason,
  });

  final String symbol;
  final String companyName;
  final String sustainabilityRating;
  final double esgScore;
  final double estimatedCo2SavingsPercent;
  final String reason;
}
