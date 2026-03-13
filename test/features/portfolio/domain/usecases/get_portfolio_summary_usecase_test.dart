import 'package:flutter_test/flutter_test.dart';

import 'package:eco_equity/features/portfolio/domain/entities/portfolio_holding.dart';
import 'package:eco_equity/features/portfolio/domain/entities/portfolio_holding_draft.dart';
import 'package:eco_equity/features/portfolio/domain/entities/stock_quote.dart';
import 'package:eco_equity/features/portfolio/domain/entities/sustainability_profile.dart';
import 'package:eco_equity/features/portfolio/domain/usecases/get_portfolio_summary_usecase.dart';

void main() {
  test('portfolio summary aggregates value and sustainability metrics', () {
    const useCase = GetPortfolioSummaryUseCase();

    final holdings = [
      PortfolioHolding(
        draft: const PortfolioHoldingDraft(
          symbol: 'AAPL',
          companyName: 'Apple Inc.',
          exchange: 'NASDAQ',
          shares: 10,
          averageCost: 180,
        ),
        quote: StockQuote(
          symbol: 'AAPL',
          companyName: 'Apple Inc.',
          exchange: 'NASDAQ',
          currency: 'USD',
          price: 220,
          changePercent: 1.2,
          fetchedAt: DateTime(2026, 3, 13),
        ),
        sustainability: const SustainabilityProfile(
          symbol: 'AAPL',
          companyName: 'Apple Inc.',
          esgScore: 80,
          annualCo2EmissionsTons: 15000000,
          carbonIntensityKgPerDollar: 0.18,
          sustainabilityRating: 'A',
          industryPercentile: 85,
          emissionsTrendTons: [18, 17, 16, 15],
          source: 'test',
          isEstimated: false,
        ),
      ),
      PortfolioHolding(
        draft: const PortfolioHoldingDraft(
          symbol: 'XOM',
          companyName: 'Exxon Mobil Corp.',
          exchange: 'NYSE',
          shares: 5,
          averageCost: 110,
        ),
        quote: StockQuote(
          symbol: 'XOM',
          companyName: 'Exxon Mobil Corp.',
          exchange: 'NYSE',
          currency: 'USD',
          price: 100,
          changePercent: -0.8,
          fetchedAt: DateTime(2026, 3, 13),
        ),
        sustainability: const SustainabilityProfile(
          symbol: 'XOM',
          companyName: 'Exxon Mobil Corp.',
          esgScore: 30,
          annualCo2EmissionsTons: 111000000,
          carbonIntensityKgPerDollar: 1.75,
          sustainabilityRating: 'D',
          industryPercentile: 10,
          emissionsTrendTons: [124, 119, 115, 111],
          source: 'test',
          isEstimated: false,
        ),
      ),
    ];

    final summary = useCase(holdings);

    expect(summary.totalValue, 2700);
    expect(summary.totalGainLoss, 350);
    expect(summary.totalCo2ImpactTons, closeTo(1.271, 0.001));
    expect(summary.greenScore, inInclusiveRange(0, 100));
    expect(summary.cleanestHolding?.symbol, 'AAPL');
    expect(summary.highestImpactHolding?.symbol, 'AAPL');
  });
}
