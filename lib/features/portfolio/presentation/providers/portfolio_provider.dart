import 'package:flutter/foundation.dart';

import '../../../../core/utils/debouncer.dart';
import '../../domain/entities/portfolio_holding.dart';
import '../../domain/entities/portfolio_holding_draft.dart';
import '../../domain/entities/portfolio_summary.dart';
import '../../domain/entities/stock_alternative.dart';
import '../../domain/entities/stock_search_result.dart';
import '../../domain/usecases/get_portfolio_summary_usecase.dart';
import '../../domain/usecases/get_stock_alternatives_usecase.dart';
import '../../domain/usecases/load_portfolio_usecase.dart';
import '../../domain/usecases/refresh_portfolio_usecase.dart';
import '../../domain/usecases/save_portfolio_usecase.dart';
import '../../domain/usecases/search_stocks_usecase.dart';

class PortfolioProvider extends ChangeNotifier {
  PortfolioProvider({
    required LoadPortfolioUseCase loadPortfolioUseCase,
    required SavePortfolioUseCase savePortfolioUseCase,
    required RefreshPortfolioUseCase refreshPortfolioUseCase,
    required SearchStocksUseCase searchStocksUseCase,
    required GetPortfolioSummaryUseCase getPortfolioSummaryUseCase,
    required GetStockAlternativesUseCase getStockAlternativesUseCase,
  }) : _loadPortfolioUseCase = loadPortfolioUseCase,
       _savePortfolioUseCase = savePortfolioUseCase,
       _refreshPortfolioUseCase = refreshPortfolioUseCase,
       _searchStocksUseCase = searchStocksUseCase,
       _getPortfolioSummaryUseCase = getPortfolioSummaryUseCase,
       _getStockAlternativesUseCase = getStockAlternativesUseCase;

  final LoadPortfolioUseCase _loadPortfolioUseCase;
  final SavePortfolioUseCase _savePortfolioUseCase;
  final RefreshPortfolioUseCase _refreshPortfolioUseCase;
  final SearchStocksUseCase _searchStocksUseCase;
  final GetPortfolioSummaryUseCase _getPortfolioSummaryUseCase;
  final GetStockAlternativesUseCase _getStockAlternativesUseCase;
  final Debouncer _searchDebouncer = Debouncer();

  final List<PortfolioHoldingDraft> _drafts = [];

  List<PortfolioHolding> _holdings = const [];
  List<StockSearchResult> _searchResults = const [];
  PortfolioSummary _summary = const PortfolioSummary.empty();
  Map<String, List<StockAlternative>> _alternativeSuggestions = const {};
  bool _isInitializing = false;
  bool _isRefreshing = false;
  bool _isSearching = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _didInit = false;

  List<PortfolioHolding> get holdings => _holdings;
  List<StockSearchResult> get searchResults => _searchResults;
  PortfolioSummary get summary => _summary;
  Map<String, List<StockAlternative>> get alternativeSuggestions =>
      _alternativeSuggestions;
  bool get isInitializing => _isInitializing;
  bool get isRefreshing => _isRefreshing;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  Future<void> initialize() async {
    if (_didInit) {
      return;
    }
    _didInit = true;
    _isInitializing = true;
    notifyListeners();

    try {
      final drafts = await _loadPortfolioUseCase();
      _drafts
        ..clear()
        ..addAll(drafts);
      await _refreshHydratedPortfolio(shouldNotify: false);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> refreshPortfolio() async {
    _isRefreshing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _refreshHydratedPortfolio(shouldNotify: false);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void onSearchQueryChanged(String value) {
    _searchQuery = value;
    if (value.trim().length < 2) {
      _isSearching = false;
      _searchResults = const [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    _searchDebouncer.run(() async {
      try {
        _searchResults = await _searchStocksUseCase(value);
      } catch (error) {
        _errorMessage = error.toString();
      } finally {
        _isSearching = false;
        notifyListeners();
      }
    });
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = const [];
    _isSearching = false;
    notifyListeners();
  }

  Future<void> addHolding({
    required String symbol,
    required String companyName,
    required String exchange,
    required double shares,
    required double averageCost,
  }) async {
    final normalizedSymbol = symbol.trim().toUpperCase();
    if (normalizedSymbol.isEmpty || shares <= 0 || averageCost <= 0) {
      return;
    }

    final existingIndex = _drafts.indexWhere(
      (draft) => draft.symbol == normalizedSymbol,
    );
    if (existingIndex >= 0) {
      final existing = _drafts[existingIndex];
      final totalShares = existing.shares + shares;
      final weightedAverage =
          ((existing.averageCost * existing.shares) + (averageCost * shares)) /
          totalShares;

      _drafts[existingIndex] = existing.copyWith(
        companyName: companyName.isNotEmpty
            ? companyName
            : existing.companyName,
        exchange: exchange.isNotEmpty ? exchange : existing.exchange,
        shares: totalShares,
        averageCost: weightedAverage,
      );
    } else {
      _drafts.add(
        PortfolioHoldingDraft(
          symbol: normalizedSymbol,
          companyName: companyName.isEmpty
              ? normalizedSymbol
              : companyName.trim(),
          exchange: exchange.isEmpty ? 'Manual' : exchange.trim(),
          shares: shares,
          averageCost: averageCost,
        ),
      );
    }

    _searchQuery = '';
    _searchResults = const [];
    await refreshPortfolio();
  }

  Future<void> removeHolding(String symbol) async {
    _drafts.removeWhere((draft) => draft.symbol == symbol.toUpperCase());
    await _savePortfolioUseCase(_drafts);
    if (_drafts.isEmpty) {
      _holdings = const [];
      _summary = const PortfolioSummary.empty();
      _alternativeSuggestions = const {};
      notifyListeners();
      return;
    }
    await refreshPortfolio();
  }

  Future<void> _refreshHydratedPortfolio({required bool shouldNotify}) async {
    _holdings = await _refreshPortfolioUseCase(_drafts);
    _summary = _getPortfolioSummaryUseCase(_holdings);
    await _savePortfolioUseCase(_drafts);
    await _loadAlternativeSuggestions();
    if (shouldNotify) {
      notifyListeners();
    }
  }

  Future<void> _loadAlternativeSuggestions() async {
    final suggestions = <String, List<StockAlternative>>{};
    final riskyHoldings = _holdings
        .where((holding) {
          return holding.sustainability.esgScore < 45 ||
              holding.sustainability.carbonIntensityKgPerDollar > 0.7;
        })
        .take(2);

    for (final holding in riskyHoldings) {
      final alternatives = await _getStockAlternativesUseCase(
        holding.symbol.toUpperCase(),
      );
      if (alternatives.isNotEmpty) {
        suggestions[holding.symbol] = alternatives;
      }
    }

    _alternativeSuggestions = suggestions;
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    super.dispose();
  }
}
