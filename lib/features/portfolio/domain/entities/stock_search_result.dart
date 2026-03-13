class StockSearchResult {
  const StockSearchResult({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.type,
    required this.currency,
  });

  final String symbol;
  final String name;
  final String exchange;
  final String type;
  final String currency;
}
