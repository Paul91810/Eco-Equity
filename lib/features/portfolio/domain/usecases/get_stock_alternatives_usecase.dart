import '../entities/stock_alternative.dart';
import '../repositories/portfolio_repository.dart';

class GetStockAlternativesUseCase {
  const GetStockAlternativesUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<List<StockAlternative>> call(String symbol) {
    return _repository.getAlternatives(symbol);
  }
}
