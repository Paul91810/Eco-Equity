import '../entities/portfolio_holding_draft.dart';
import '../repositories/portfolio_repository.dart';

class LoadPortfolioUseCase {
  const LoadPortfolioUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<List<PortfolioHoldingDraft>> call() {
    return _repository.loadPortfolio();
  }
}
