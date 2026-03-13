import '../../domain/entities/stock_search_result.dart';

class StockSearchResultModel extends StockSearchResult {
  const StockSearchResultModel({
    required super.symbol,
    required super.name,
    required super.exchange,
    required super.type,
    required super.currency,
  });

  factory StockSearchResultModel.fromYahooJson(Map<String, dynamic> json) {
    return StockSearchResultModel(
      symbol: (json['symbol'] as String? ?? '').toUpperCase(),
      name:
          json['longname'] as String? ??
          json['shortname'] as String? ??
          (json['symbol'] as String? ?? '').toUpperCase(),
      exchange:
          json['exchDisp'] as String? ??
          json['exchange'] as String? ??
          'US Market',
      type: json['quoteType'] as String? ?? 'EQUITY',
      currency: json['currency'] as String? ?? 'USD',
    );
  }
}
