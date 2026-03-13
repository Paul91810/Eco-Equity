import '../../domain/entities/portfolio_holding.dart';
import '../../domain/entities/portfolio_holding_draft.dart';
import '../../domain/entities/stock_alternative.dart';
import '../../domain/entities/stock_search_result.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/demo_catalog.dart';
import '../datasources/market_remote_data_source.dart';
import '../datasources/portfolio_local_data_source.dart';
import '../datasources/sustainability_remote_data_source.dart';
import '../models/holding_draft_model.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl({
    required this.marketRemoteDataSource,
    required this.sustainabilityRemoteDataSource,
    required this.localDataSource,
  });

  final MarketRemoteDataSource marketRemoteDataSource;
  final SustainabilityRemoteDataSource sustainabilityRemoteDataSource;
  final PortfolioLocalDataSource localDataSource;

  @override
  Future<List<PortfolioHoldingDraft>> loadPortfolio() async {
    return localDataSource.loadPortfolio();
  }

  @override
  Future<void> savePortfolio(List<PortfolioHoldingDraft> drafts) async {
    final models = drafts
        .map(HoldingDraftModel.fromEntity)
        .toList(growable: false);
    await localDataSource.savePortfolio(models);
  }

  @override
  Future<List<PortfolioHolding>> hydratePortfolio(
    List<PortfolioHoldingDraft> drafts,
  ) async {
    return Future.wait(
      drafts.map((draft) async {
        final quote = await marketRemoteDataSource.fetchQuote(
          draft.symbol,
          fallbackName: draft.companyName,
          exchange: draft.exchange,
        );
        final sustainability = await sustainabilityRemoteDataSource
            .fetchProfile(draft.symbol, companyName: draft.companyName);
        return PortfolioHolding(
          draft: draft,
          quote: quote,
          sustainability: sustainability,
        );
      }),
    );
  }

  @override
  Future<List<StockSearchResult>> searchStocks(String query) {
    return marketRemoteDataSource.searchStocks(query);
  }

  @override
  Future<List<StockAlternative>> getAlternatives(String symbol) async {
    return List<StockAlternative>.unmodifiable(
      DemoCatalog.alternatives(symbol),
    );
  }
}
