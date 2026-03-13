import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../models/stock_quote_model.dart';
import '../models/stock_search_result_model.dart';
import 'demo_catalog.dart';

class MarketRemoteDataSource {
  MarketRemoteDataSource({required this.dio});

  final Dio dio;

  Future<List<StockSearchResultModel>> searchStocks(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return DemoCatalog.search(query);
    }

    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/v1/finance/search',
        queryParameters: {
          'q': normalized,
          'quotesCount': 8,
          'newsCount': 0,
          'lang': 'en-US',
          'region': 'US',
        },
      );

      final quotes =
          (response.data?['quotes'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .where(
                (item) =>
                    (item['quoteType'] as String? ?? 'EQUITY').toUpperCase() ==
                    'EQUITY',
              )
              .map(StockSearchResultModel.fromYahooJson)
              .where((item) => item.symbol.isNotEmpty)
              .toList(growable: false);

      return quotes.isEmpty ? DemoCatalog.search(query) : quotes;
    } on DioException {
      return DemoCatalog.search(query);
    } catch (error) {
      throw AppException('Unable to search stocks: $error');
    }
  }

  Future<StockQuoteModel> fetchQuote(
    String symbol, {
    String? fallbackName,
    String? exchange,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/v7/finance/quote',
        queryParameters: {'symbols': symbol.toUpperCase()},
      );

      final results = response.data?['quoteResponse']?['result'];
      if (results is List) {
        for (final item in results) {
          if (item is Map<String, dynamic>) {
            return StockQuoteModel.fromYahooJson(
              item,
              symbol: symbol,
              fallbackName: fallbackName,
              fallbackExchange: exchange,
            );
          }
        }
      }

      return DemoCatalog.quote(
        symbol,
        fallbackName: fallbackName,
        exchange: exchange,
      );
    } on DioException {
      return DemoCatalog.quote(
        symbol,
        fallbackName: fallbackName,
        exchange: exchange,
      );
    } catch (error) {
      throw AppException('Unable to fetch quote for $symbol: $error');
    }
  }
}
