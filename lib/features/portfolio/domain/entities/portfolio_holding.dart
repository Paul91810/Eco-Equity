import 'portfolio_holding_draft.dart';
import 'stock_quote.dart';
import 'sustainability_profile.dart';

class PortfolioHolding {
  const PortfolioHolding({
    required this.draft,
    required this.quote,
    required this.sustainability,
  });

  final PortfolioHoldingDraft draft;
  final StockQuote quote;
  final SustainabilityProfile sustainability;

  String get symbol => draft.symbol;
  String get companyName => quote.companyName;
  String get exchange => quote.exchange;
  double get shares => draft.shares;
  double get averageCost => draft.averageCost;
  double get costBasis => draft.shares * draft.averageCost;
  double get marketValue => draft.shares * quote.price;
  double get gainLoss => marketValue - costBasis;
  double get gainLossPercent =>
      costBasis == 0 ? 0 : (gainLoss / costBasis) * 100;

  double get co2ImpactTons =>
      (marketValue * sustainability.carbonIntensityKgPerDollar) / 1000;
}
