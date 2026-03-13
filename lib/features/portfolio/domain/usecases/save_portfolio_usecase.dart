import '../entities/portfolio_holding_draft.dart';
import '../repositories/portfolio_repository.dart';

class SavePortfolioUseCase {
  const SavePortfolioUseCase(this._repository);

  final PortfolioRepository _repository;

  Future<void> call(List<PortfolioHoldingDraft> drafts) {
    return _repository.savePortfolio(drafts);
  }
}
