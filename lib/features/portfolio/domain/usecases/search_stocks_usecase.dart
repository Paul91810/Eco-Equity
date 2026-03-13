import '../entities/stock_search_result.dart';
import '../repositories/portfolio_repository.dart';

class SearchStocksUseCase {
  const SearchStocksUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<List<StockSearchResult>> call(String query) {
    return _repository.searchStocks(query);
  }
}
