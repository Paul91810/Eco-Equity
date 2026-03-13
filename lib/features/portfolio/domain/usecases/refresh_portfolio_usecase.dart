import '../entities/portfolio_holding.dart';
import '../entities/portfolio_holding_draft.dart';
import '../repositories/portfolio_repository.dart';

class RefreshPortfolioUseCase {
  const RefreshPortfolioUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<List<PortfolioHolding>> call(List<PortfolioHoldingDraft> drafts) {
    return _repository.hydratePortfolio(drafts);
  }
}
