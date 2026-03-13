import '../../domain/entities/stock_quote.dart';

class StockQuoteModel extends StockQuote {
  const StockQuoteModel({
    required super.symbol,
    required super.companyName,
    required super.exchange,
    required super.currency,
    required super.price,
    required super.changePercent,
    required super.fetchedAt,
  });

  factory StockQuoteModel.fromYahooJson(
    Map<String, dynamic> json, {
    required String symbol,
    String? fallbackName,
    String? fallbackExchange,
  }) {
    return StockQuoteModel(
      symbol: symbol.toUpperCase(),
      companyName:
          json['longName'] as String? ??
          json['shortName'] as String? ??
          fallbackName ??
          symbol.toUpperCase(),
      exchange:
          json['fullExchangeName'] as String? ??
          json['exchange'] as String? ??
          fallbackExchange ??
          'US Market',
      currency: json['currency'] as String? ?? 'USD',
      price: (json['regularMarketPrice'] as num? ?? 0).toDouble(),
      changePercent: (json['regularMarketChangePercent'] as num? ?? 0)
          .toDouble(),
      fetchedAt: DateTime.now(),
    );
  }
}
