import '../../domain/entities/portfolio_holding_draft.dart';
import '../../domain/entities/stock_alternative.dart';
import '../models/stock_quote_model.dart';
import '../models/stock_search_result_model.dart';
import '../models/sustainability_profile_model.dart';

class DemoCatalog {
  const DemoCatalog._();

  static final List<_DemoStockSeed> _stocks = [
    _DemoStockSeed(
      symbol: 'AAPL',
      name: 'Apple Inc.',
      exchange: 'NASDAQ',
      price: 221.14,
      changePercent: 0.84,
      esgScore: 78,
      annualCo2EmissionsTons: 15600000,
      carbonIntensityKgPerDollar: 0.18,
      sustainabilityRating: 'A',
      percentile: 82,
      emissionsTrend: [18200000, 17300000, 16500000, 15600000],
    ),
    _DemoStockSeed(
      symbol: 'MSFT',
      name: 'Microsoft Corp.',
      exchange: 'NASDAQ',
      price: 429.37,
      changePercent: 1.16,
      esgScore: 85,
      annualCo2EmissionsTons: 12600000,
      carbonIntensityKgPerDollar: 0.14,
      sustainabilityRating: 'A+',
      percentile: 91,
      emissionsTrend: [15100000, 14200000, 13300000, 12600000],
    ),
    _DemoStockSeed(
      symbol: 'NVDA',
      name: 'NVIDIA Corp.',
      exchange: 'NASDAQ',
      price: 913.42,
      changePercent: 2.31,
      esgScore: 81,
      annualCo2EmissionsTons: 5200000,
      carbonIntensityKgPerDollar: 0.15,
      sustainabilityRating: 'A',
      percentile: 87,
      emissionsTrend: [6400000, 5900000, 5530000, 5200000],
    ),
    _DemoStockSeed(
      symbol: 'GOOGL',
      name: 'Alphabet Inc.',
      exchange: 'NASDAQ',
      price: 172.58,
      changePercent: -0.42,
      esgScore: 74,
      annualCo2EmissionsTons: 10300000,
      carbonIntensityKgPerDollar: 0.21,
      sustainabilityRating: 'A',
      percentile: 79,
      emissionsTrend: [11900000, 11200000, 10800000, 10300000],
    ),
    _DemoStockSeed(
      symbol: 'AMZN',
      name: 'Amazon.com Inc.',
      exchange: 'NASDAQ',
      price: 181.21,
      changePercent: 0.33,
      esgScore: 61,
      annualCo2EmissionsTons: 71600000,
      carbonIntensityKgPerDollar: 0.68,
      sustainabilityRating: 'B',
      percentile: 58,
      emissionsTrend: [81000000, 77000000, 74100000, 71600000],
    ),
    _DemoStockSeed(
      symbol: 'TSLA',
      name: 'Tesla Inc.',
      exchange: 'NASDAQ',
      price: 198.44,
      changePercent: -1.82,
      esgScore: 56,
      annualCo2EmissionsTons: 10500000,
      carbonIntensityKgPerDollar: 0.42,
      sustainabilityRating: 'C',
      percentile: 47,
      emissionsTrend: [8300000, 9200000, 9800000, 10500000],
    ),
    _DemoStockSeed(
      symbol: 'NEE',
      name: 'NextEra Energy Inc.',
      exchange: 'NYSE',
      price: 63.92,
      changePercent: 0.57,
      esgScore: 88,
      annualCo2EmissionsTons: 3900000,
      carbonIntensityKgPerDollar: 0.11,
      sustainabilityRating: 'A+',
      percentile: 94,
      emissionsTrend: [6100000, 5400000, 4600000, 3900000],
    ),
    _DemoStockSeed(
      symbol: 'FSLR',
      name: 'First Solar Inc.',
      exchange: 'NASDAQ',
      price: 176.73,
      changePercent: 1.41,
      esgScore: 83,
      annualCo2EmissionsTons: 2100000,
      carbonIntensityKgPerDollar: 0.09,
      sustainabilityRating: 'A',
      percentile: 90,
      emissionsTrend: [2900000, 2600000, 2290000, 2100000],
    ),
    _DemoStockSeed(
      symbol: 'ENPH',
      name: 'Enphase Energy Inc.',
      exchange: 'NASDAQ',
      price: 129.18,
      changePercent: 1.08,
      esgScore: 79,
      annualCo2EmissionsTons: 1800000,
      carbonIntensityKgPerDollar: 0.08,
      sustainabilityRating: 'A',
      percentile: 86,
      emissionsTrend: [2300000, 2100000, 1940000, 1800000],
    ),
    _DemoStockSeed(
      symbol: 'BEPC',
      name: 'Brookfield Renewable Corp.',
      exchange: 'NYSE',
      price: 31.44,
      changePercent: 0.66,
      esgScore: 86,
      annualCo2EmissionsTons: 2600000,
      carbonIntensityKgPerDollar: 0.1,
      sustainabilityRating: 'A+',
      percentile: 92,
      emissionsTrend: [3100000, 2940000, 2790000, 2600000],
    ),
    _DemoStockSeed(
      symbol: 'XOM',
      name: 'Exxon Mobil Corp.',
      exchange: 'NYSE',
      price: 108.52,
      changePercent: -0.94,
      esgScore: 29,
      annualCo2EmissionsTons: 111000000,
      carbonIntensityKgPerDollar: 1.75,
      sustainabilityRating: 'D',
      percentile: 12,
      emissionsTrend: [124000000, 119000000, 115000000, 111000000],
    ),
    _DemoStockSeed(
      symbol: 'CVX',
      name: 'Chevron Corp.',
      exchange: 'NYSE',
      price: 153.67,
      changePercent: -0.28,
      esgScore: 34,
      annualCo2EmissionsTons: 94800000,
      carbonIntensityKgPerDollar: 1.48,
      sustainabilityRating: 'D',
      percentile: 18,
      emissionsTrend: [101000000, 98600000, 96700000, 94800000],
    ),
  ];

  static List<PortfolioHoldingDraft> starterPortfolio() {
    return const [
      PortfolioHoldingDraft(
        symbol: 'AAPL',
        companyName: 'Apple Inc.',
        exchange: 'NASDAQ',
        shares: 12,
        averageCost: 178.20,
      ),
      PortfolioHoldingDraft(
        symbol: 'TSLA',
        companyName: 'Tesla Inc.',
        exchange: 'NASDAQ',
        shares: 8,
        averageCost: 214.40,
      ),
      PortfolioHoldingDraft(
        symbol: 'NEE',
        companyName: 'NextEra Energy Inc.',
        exchange: 'NYSE',
        shares: 14,
        averageCost: 58.60,
      ),
    ];
  }

  static List<StockSearchResultModel> search(String query) {
    final normalized = query.trim().toUpperCase();
    if (normalized.isEmpty) {
      return _stocks
          .take(6)
          .map(
            (seed) => StockSearchResultModel(
              symbol: seed.symbol,
              name: seed.name,
              exchange: seed.exchange,
              type: 'EQUITY',
              currency: 'USD',
            ),
          )
          .toList(growable: false);
    }

    return _stocks
        .where(
          (seed) =>
              seed.symbol.contains(normalized) ||
              seed.name.toUpperCase().contains(normalized),
        )
        .map(
          (seed) => StockSearchResultModel(
            symbol: seed.symbol,
            name: seed.name,
            exchange: seed.exchange,
            type: 'EQUITY',
            currency: 'USD',
          ),
        )
        .toList(growable: false);
  }

  static StockQuoteModel quote(
    String symbol, {
    String? fallbackName,
    String? exchange,
  }) {
    final seed = _findSeed(symbol);
    if (seed != null) {
      return StockQuoteModel(
        symbol: seed.symbol,
        companyName: seed.name,
        exchange: seed.exchange,
        currency: 'USD',
        price: seed.price,
        changePercent: seed.changePercent,
        fetchedAt: DateTime.now(),
      );
    }

    return StockQuoteModel(
      symbol: symbol.toUpperCase(),
      companyName: fallbackName ?? symbol.toUpperCase(),
      exchange: exchange ?? 'Manual',
      currency: 'USD',
      price: 100 + (symbol.length * 7.25),
      changePercent:
          ((symbol.codeUnits.fold<int>(0, (sum, code) => sum + code) % 900) /
              100) -
          4.5,
      fetchedAt: DateTime.now(),
    );
  }

  static SustainabilityProfileModel sustainability(
    String symbol, {
    String? companyName,
  }) {
    final seed = _findSeed(symbol);
    if (seed != null) {
      return SustainabilityProfileModel(
        symbol: seed.symbol,
        companyName: seed.name,
        esgScore: seed.esgScore,
        annualCo2EmissionsTons: seed.annualCo2EmissionsTons,
        carbonIntensityKgPerDollar: seed.carbonIntensityKgPerDollar,
        sustainabilityRating: seed.sustainabilityRating,
        industryPercentile: seed.percentile,
        emissionsTrendTons: seed.emissionsTrend,
        source: 'Eco Equity demo catalog',
        isEstimated: true,
      );
    }

    final hash = symbol.toUpperCase().codeUnits.fold<int>(
      0,
      (sum, unit) => sum + unit,
    );
    final esgScore = 45 + (hash % 35);
    final annualEmissions = 2500000 + (hash * 1400);
    final carbonIntensity = 0.18 + ((hash % 70) / 100);

    return SustainabilityProfileModel(
      symbol: symbol.toUpperCase(),
      companyName: companyName ?? symbol.toUpperCase(),
      esgScore: esgScore.toDouble(),
      annualCo2EmissionsTons: annualEmissions.toDouble(),
      carbonIntensityKgPerDollar: carbonIntensity,
      sustainabilityRating: _ratingFromScore(esgScore.toDouble()),
      industryPercentile: (hash % 100).toDouble(),
      emissionsTrendTons: [
        annualEmissions * 1.12,
        annualEmissions * 1.06,
        annualEmissions * 1.02,
        annualEmissions.toDouble(),
      ],
      source: 'Eco Equity estimated fallback',
      isEstimated: true,
    );
  }

  static List<StockAlternative> alternatives(String symbol) {
    final normalized = symbol.toUpperCase();
    final lookup = <String, List<StockAlternative>>{
      'XOM': const [
        StockAlternative(
          symbol: 'BEPC',
          companyName: 'Brookfield Renewable Corp.',
          sustainabilityRating: 'A+',
          esgScore: 86,
          estimatedCo2SavingsPercent: 94,
          reason:
              'Renewables-heavy utility exposure with materially lower carbon intensity.',
        ),
        StockAlternative(
          symbol: 'NEE',
          companyName: 'NextEra Energy Inc.',
          sustainabilityRating: 'A+',
          esgScore: 88,
          estimatedCo2SavingsPercent: 93,
          reason:
              'Large-cap energy name with stronger ESG leadership and cleaner generation mix.',
        ),
      ],
      'CVX': const [
        StockAlternative(
          symbol: 'FSLR',
          companyName: 'First Solar Inc.',
          sustainabilityRating: 'A',
          esgScore: 83,
          estimatedCo2SavingsPercent: 90,
          reason:
              'Solar manufacturer with meaningfully lower emissions intensity than oil majors.',
        ),
        StockAlternative(
          symbol: 'ENPH',
          companyName: 'Enphase Energy Inc.',
          sustainabilityRating: 'A',
          esgScore: 79,
          estimatedCo2SavingsPercent: 89,
          reason:
              'Distributed energy platform aligned with low-carbon electrification growth.',
        ),
      ],
      'TSLA': const [
        StockAlternative(
          symbol: 'NEE',
          companyName: 'NextEra Energy Inc.',
          sustainabilityRating: 'A+',
          esgScore: 88,
          estimatedCo2SavingsPercent: 74,
          reason:
              'A steadier clean-energy profile if you want lower reported emissions exposure.',
        ),
        StockAlternative(
          symbol: 'FSLR',
          companyName: 'First Solar Inc.',
          sustainabilityRating: 'A',
          esgScore: 83,
          estimatedCo2SavingsPercent: 69,
          reason:
              'Clean-energy equity with stronger sustainability metrics in this demo dataset.',
        ),
      ],
      'AMZN': const [
        StockAlternative(
          symbol: 'MSFT',
          companyName: 'Microsoft Corp.',
          sustainabilityRating: 'A+',
          esgScore: 85,
          estimatedCo2SavingsPercent: 79,
          reason:
              'Comparable mega-cap growth profile with lower emissions intensity and a higher ESG score.',
        ),
        StockAlternative(
          symbol: 'AAPL',
          companyName: 'Apple Inc.',
          sustainabilityRating: 'A',
          esgScore: 78,
          estimatedCo2SavingsPercent: 73,
          reason:
              'Consumer tech exposure with stronger portfolio-level green score contribution.',
        ),
      ],
    };

    return lookup[normalized] ?? const [];
  }

  static _DemoStockSeed? _findSeed(String symbol) {
    final normalized = symbol.toUpperCase();
    for (final seed in _stocks) {
      if (seed.symbol == normalized) {
        return seed;
      }
    }
    return null;
  }

  static String _ratingFromScore(double score) {
    if (score >= 80) {
      return 'A+';
    }
    if (score >= 70) {
      return 'A';
    }
    if (score >= 60) {
      return 'B';
    }
    if (score >= 45) {
      return 'C';
    }
    return 'D';
  }
}

class _DemoStockSeed {
  const _DemoStockSeed({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.price,
    required this.changePercent,
    required this.esgScore,
    required this.annualCo2EmissionsTons,
    required this.carbonIntensityKgPerDollar,
    required this.sustainabilityRating,
    required this.percentile,
    required this.emissionsTrend,
  });

  final String symbol;
  final String name;
  final String exchange;
  final double price;
  final double changePercent;
  final double esgScore;
  final double annualCo2EmissionsTons;
  final double carbonIntensityKgPerDollar;
  final String sustainabilityRating;
  final double percentile;
  final List<double> emissionsTrend;
}
