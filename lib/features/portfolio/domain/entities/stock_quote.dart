class StockQuote {
  const StockQuote({
    required this.symbol,
    required this.companyName,
    required this.exchange,
    required this.currency,
    required this.price,
    required this.changePercent,
    required this.fetchedAt,
  });

  final String symbol;
  final String companyName;
  final String exchange;
  final String currency;
  final double price;
  final double changePercent;
  final DateTime fetchedAt;
}
