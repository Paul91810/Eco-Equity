import '../entities/portfolio_holding.dart';
import '../entities/portfolio_holding_draft.dart';
import '../entities/stock_alternative.dart';
import '../entities/stock_search_result.dart';

abstract class PortfolioRepository {
  Future<List<PortfolioHoldingDraft>> loadPortfolio();

  Future<void> savePortfolio(List<PortfolioHoldingDraft> drafts);

  Future<List<PortfolioHolding>> hydratePortfolio(
    List<PortfolioHoldingDraft> drafts,
  );

  Future<List<StockSearchResult>> searchStocks(String query);

  Future<List<StockAlternative>> getAlternatives(String symbol);
}
